-- Enable pg_net for async HTTP calls from Postgres triggers to Supabase Edge Functions
CREATE EXTENSION IF NOT EXISTS pg_net WITH SCHEMA extensions;

CREATE SCHEMA IF NOT EXISTS private;
REVOKE ALL ON SCHEMA private FROM PUBLIC, anon, authenticated;

CREATE TABLE IF NOT EXISTS private.push_webhook_config (
  key text PRIMARY KEY,
  value text NOT NULL
);

REVOKE ALL ON TABLE private.push_webhook_config FROM PUBLIC, anon, authenticated;

INSERT INTO private.push_webhook_config (key, value)
VALUES ('webhook_secret', 'pb_push_wh_9f3c7a2e8b4d1064c5a9e2f7813d4b60')
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;

CREATE OR REPLACE FUNCTION private.notify_push_webhook()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions, private
AS $$
DECLARE
  v_secret text;
  v_payload jsonb;
BEGIN
  -- Only notify on exams when published
  IF TG_TABLE_NAME = 'exams' AND TG_OP = 'UPDATE' THEN
    IF NOT (COALESCE(OLD.is_published, false) = false AND COALESCE(NEW.is_published, false) = true) THEN
      RETURN NEW;
    END IF;
  END IF;

  IF TG_TABLE_NAME = 'exams' AND TG_OP = 'INSERT' THEN
    IF COALESCE(NEW.is_published, false) = false THEN
      RETURN NEW;
    END IF;
  END IF;

  SELECT value INTO v_secret
  FROM private.push_webhook_config
  WHERE key = 'webhook_secret';

  v_payload := jsonb_build_object(
    'table', TG_TABLE_NAME,
    'op', TG_OP,
    'record', to_jsonb(NEW),
    'old_record', CASE WHEN TG_OP = 'UPDATE' THEN to_jsonb(OLD) ELSE NULL END
  );

  PERFORM net.http_post(
    url := 'https://fhyytlspoipggkkqbeow.supabase.co/functions/v1/send-push-notification',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'x-webhook-secret', COALESCE(v_secret, '')
    ),
    body := v_payload
  );

  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION private.notify_push_webhook() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS trg_push_announcements ON public.announcements;
CREATE TRIGGER trg_push_announcements
AFTER INSERT ON public.announcements
FOR EACH ROW
EXECUTE FUNCTION private.notify_push_webhook();

DROP TRIGGER IF EXISTS trg_push_results ON public.results;
CREATE TRIGGER trg_push_results
AFTER INSERT OR UPDATE OF marks_obtained, total_marks ON public.results
FOR EACH ROW
EXECUTE FUNCTION private.notify_push_webhook();

DROP TRIGGER IF EXISTS trg_push_exams ON public.exams;
CREATE TRIGGER trg_push_exams
AFTER INSERT OR UPDATE OF is_published ON public.exams
FOR EACH ROW
EXECUTE FUNCTION private.notify_push_webhook();
