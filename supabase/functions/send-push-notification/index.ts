import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

interface ServiceAccount {
  project_id: string;
  client_email: string;
  private_key: string;
}

interface WebhookPayload {
  table: "announcements" | "results" | "exams";
  op: "INSERT" | "UPDATE";
  record: Record<string, unknown>;
  old_record?: Record<string, unknown> | null;
}

function base64UrlEncode(input: Uint8Array | string): string {
  const bytes =
    typeof input === "string" ? new TextEncoder().encode(input) : input;
  let binary = "";
  for (const byte of bytes) {
    binary += String.fromCharCode(byte);
  }
  return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

function pemToDer(pem: string): ArrayBuffer {
  const cleaned = pem
    .replace(/-----BEGIN PRIVATE KEY-----/g, "")
    .replace(/-----END PRIVATE KEY-----/g, "")
    .replace(/\s+/g, "");
  const binary = atob(cleaned);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) {
    bytes[i] = binary.charCodeAt(i);
  }
  return bytes.buffer;
}

async function getFcmAccessToken(sa: ServiceAccount): Promise<string> {
  const now = Math.floor(Date.now() / 1000);
  const header = base64UrlEncode(JSON.stringify({ alg: "RS256", typ: "JWT" }));
  const claim = base64UrlEncode(
    JSON.stringify({
      iss: sa.client_email,
      scope: "https://www.googleapis.com/auth/firebase.messaging",
      aud: "https://oauth2.googleapis.com/token",
      iat: now,
      exp: now + 3600,
    }),
  );

  const signingInput = `${header}.${claim}`;
  const key = await crypto.subtle.importKey(
    "pkcs8",
    pemToDer(sa.private_key),
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );

  const signature = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    key,
    new TextEncoder().encode(signingInput),
  );

  const jwt = `${signingInput}.${base64UrlEncode(new Uint8Array(signature))}`;

  const tokenResp = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: jwt,
    }),
  });

  if (!tokenResp.ok) {
    const errText = await tokenResp.text();
    throw new Error(`OAuth token exchange failed: ${errText}`);
  }

  const tokenData = await tokenResp.json();
  return tokenData.access_token as string;
}

Deno.serve(async (req: Request) => {
  try {
    if (req.method !== "POST") {
      return new Response("Method Not Allowed", { status: 405 });
    }

    const expectedSecret = Deno.env.get("PUSH_WEBHOOK_SECRET");
    if (expectedSecret) {
      const provided = req.headers.get("x-webhook-secret");
      if (provided !== expectedSecret) {
        return new Response(JSON.stringify({ error: "Unauthorized" }), {
          status: 401,
          headers: { "Content-Type": "application/json" },
        });
      }
    }

    const serviceAccountRaw = Deno.env.get("FIREBASE_SERVICE_ACCOUNT");
    if (!serviceAccountRaw) {
      return new Response(
        JSON.stringify({
          ok: false,
          reason: "FIREBASE_SERVICE_ACCOUNT secret not configured",
        }),
        { status: 200, headers: { "Content-Type": "application/json" } },
      );
    }

    const sa: ServiceAccount = JSON.parse(serviceAccountRaw);
    const payload: WebhookPayload = await req.json();

    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const supabase = createClient(supabaseUrl, serviceRoleKey);

    let title = "ParentBridge Update";
    let body = "You have a new school update.";
    let data: Record<string, string> = { type: "general" };
    let tokens: string[] = [];

    if (payload.table === "announcements") {
      const ann = payload.record;
      const classId = ann.class_id as string | null;
      title = `New Announcement: ${String(ann.title ?? "School Notice")}`;
      const rawBody = String(ann.body ?? "");
      body = rawBody.length > 140 ? `${rawBody.slice(0, 137)}...` : rawBody;
      data = {
        type: "announcement",
        announcement_id: String(ann.id ?? ""),
      };

      if (!classId) {
        const { data: parents } = await supabase
          .from("profiles")
          .select("fcm_token")
          .eq("role", "parent")
          .eq("is_active", true)
          .not("fcm_token", "is", null);
        tokens = (parents ?? [])
          .map((p) => p.fcm_token as string | null)
          .filter((t): t is string => Boolean(t));
      } else {
        const { data: students } = await supabase
          .from("students")
          .select("id")
          .eq("class_id", classId);
        const studentIds = (students ?? []).map((s) => s.id as string);
        if (studentIds.length > 0) {
          const { data: links } = await supabase
            .from("parent_students")
            .select("parent_id")
            .in("student_id", studentIds);
          const parentIds = [
            ...new Set((links ?? []).map((l) => l.parent_id as string)),
          ];
          if (parentIds.length > 0) {
            const { data: parents } = await supabase
              .from("profiles")
              .select("fcm_token")
              .in("id", parentIds)
              .eq("is_active", true)
              .not("fcm_token", "is", null);
            tokens = (parents ?? [])
              .map((p) => p.fcm_token as string | null)
              .filter((t): t is string => Boolean(t));
          }
        }
      }
    } else if (payload.table === "results") {
      const res = payload.record;
      const examId = String(res.exam_id ?? "");
      const studentId = String(res.student_id ?? "");
      const subjectId = String(res.subject_id ?? "");

      const { data: exam } = await supabase
        .from("exams")
        .select("name, term, is_published")
        .eq("id", examId)
        .maybeSingle();

      if (!exam || !exam.is_published) {
        return new Response(
          JSON.stringify({ ok: true, skipped: "Exam not published yet" }),
          { status: 200, headers: { "Content-Type": "application/json" } },
        );
      }

      const [{ data: student }, { data: subject }, { data: links }] =
        await Promise.all([
          supabase
            .from("students")
            .select("full_name")
            .eq("id", studentId)
            .maybeSingle(),
          supabase
            .from("subjects")
            .select("name")
            .eq("id", subjectId)
            .maybeSingle(),
          supabase
            .from("parent_students")
            .select("parent_id")
            .eq("student_id", studentId),
        ]);

      const studentName = String(student?.full_name ?? "your child");
      const subjectName = String(subject?.name ?? "Subject");
      const obtained = res.marks_obtained ?? "";
      const total = res.total_marks ?? "";
      title = `Marks Updated: ${studentName}`;
      body = `${subjectName}: ${obtained}/${total} (${exam.name ?? exam.term ?? "Exam"})`;
      data = {
        type: "marks",
        exam_id: examId,
        student_id: studentId,
      };

      const parentIds = [
        ...new Set((links ?? []).map((l) => l.parent_id as string)),
      ];
      if (parentIds.length > 0) {
        const { data: parents } = await supabase
          .from("profiles")
          .select("fcm_token")
          .in("id", parentIds)
          .eq("is_active", true)
          .not("fcm_token", "is", null);
        tokens = (parents ?? [])
          .map((p) => p.fcm_token as string | null)
          .filter((t): t is string => Boolean(t));
      }
    } else if (payload.table === "exams") {
      const exam = payload.record;
      const examId = String(exam.id ?? "");
      const classId = exam.class_id as string | null;

      let classLabel = "your child's class";
      let studentIds: string[] = [];

      if (classId) {
        const [{ data: cls }, { data: students }] = await Promise.all([
          supabase
            .from("classes")
            .select("name, section")
            .eq("id", classId)
            .maybeSingle(),
          supabase.from("students").select("id").eq("class_id", classId),
        ]);
        if (cls) {
          classLabel = `Class ${cls.name}-${cls.section}`;
        }
        studentIds = (students ?? []).map((s) => s.id as string);
      } else {
        const { data: resultRows } = await supabase
          .from("results")
          .select("student_id")
          .eq("exam_id", examId);
        studentIds = [
          ...new Set((resultRows ?? []).map((r) => r.student_id as string)),
        ];
      }

      title = `Result Published: ${String(exam.name ?? "Exam Result")}`;
      body = `${String(exam.term ?? "Term")} exam results are now available for ${classLabel}.`;
      data = {
        type: "result",
        exam_id: examId,
      };

      if (studentIds.length > 0) {
        const { data: links } = await supabase
          .from("parent_students")
          .select("parent_id")
          .in("student_id", studentIds);
        const parentIds = [
          ...new Set((links ?? []).map((l) => l.parent_id as string)),
        ];
        if (parentIds.length > 0) {
          const { data: parents } = await supabase
            .from("profiles")
            .select("fcm_token")
            .in("id", parentIds)
            .eq("is_active", true)
            .not("fcm_token", "is", null);
          tokens = (parents ?? [])
            .map((p) => p.fcm_token as string | null)
            .filter((t): t is string => Boolean(t));
        }
      }
    }

    const uniqueTokens = [...new Set(tokens)];
    if (uniqueTokens.length === 0) {
      return new Response(
        JSON.stringify({ ok: true, sent: 0, reason: "No recipient tokens" }),
        { status: 200, headers: { "Content-Type": "application/json" } },
      );
    }

    const accessToken = await getFcmAccessToken(sa);
    const fcmUrl = `https://fcm.googleapis.com/v1/projects/${sa.project_id}/messages:send`;

    const results = await Promise.all(
      uniqueTokens.map(async (token) => {
        const resp = await fetch(fcmUrl, {
          method: "POST",
          headers: {
            Authorization: `Bearer ${accessToken}`,
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            message: {
              token,
              notification: { title, body },
              data,
              android: {
                priority: "high",
                notification: {
                  channel_id: "parent_bridge_updates",
                },
              },
            },
          }),
        });
        return { ok: resp.ok, status: resp.status };
      }),
    );

    const sent = results.filter((r) => r.ok).length;
    return new Response(
      JSON.stringify({ ok: true, sent, total: uniqueTokens.length }),
      { status: 200, headers: { "Content-Type": "application/json" } },
    );
  } catch (err) {
    return new Response(
      JSON.stringify({ ok: false, error: String(err) }),
      { status: 500, headers: { "Content-Type": "application/json" } },
    );
  }
});
