import React, { createContext, useCallback, useContext, useEffect, useRef, useState } from 'react';
import type { Session, User } from '@supabase/supabase-js';
import { supabase, type ProfileRow } from '../lib/supabase';

export const SESSION_TIMEOUT_MS = 30 * 60 * 1000; // 30 minutes
const LAST_ACTIVITY_KEY = 'pb-last-activity';

interface AuthContextValue {
  session: Session | null;
  user: User | null;
  profile: ProfileRow | null;
  loading: boolean;
  sessionExpiredMessage: string | null;
  clearSessionExpiredMessage: () => void;
  signIn: (email: string, password: string) => Promise<{ error: string | null; role?: ProfileRow['role'] }>;
  signOut: () => Promise<void>;
  sendPasswordReset: (email: string) => Promise<{ error: string | null }>;
  refreshProfile: () => Promise<void>;
}

const AuthContext = createContext<AuthContextValue | undefined>(undefined);

export const AuthProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [session, setSession] = useState<Session | null>(null);
  const [user, setUser] = useState<User | null>(null);
  const [profile, setProfile] = useState<ProfileRow | null>(null);
  const [loading, setLoading] = useState(true);
  const [sessionExpiredMessage, setSessionExpiredMessage] = useState<string | null>(null);
  const lastThrottleRef = useRef<number>(0);

  const clearSessionExpiredMessage = useCallback(() => {
    setSessionExpiredMessage(null);
  }, []);

  const isStoredSessionExpired = useCallback((): boolean => {
    const raw = window.localStorage.getItem(LAST_ACTIVITY_KEY);
    if (!raw) return false;
    const last = Number(raw);
    if (Number.isNaN(last)) return false;
    return Date.now() - last >= SESSION_TIMEOUT_MS;
  }, []);

  const touchActivity = useCallback(() => {
    window.localStorage.setItem(LAST_ACTIVITY_KEY, String(Date.now()));
  }, []);

  const fetchProfile = useCallback(async (userId: string): Promise<ProfileRow | null> => {
    const { data, error } = await supabase
      .from('profiles')
      .select('*')
      .eq('id', userId)
      .single();

    if (error || !data) {
      return null;
    }
    return data as ProfileRow;
  }, []);

  const refreshProfile = useCallback(async () => {
    if (!user) return;
    const p = await fetchProfile(user.id);
    setProfile(p);
  }, [user, fetchProfile]);

  useEffect(() => {
    let mounted = true;

    supabase.auth.getSession().then(async ({ data: { session: initialSession } }) => {
      if (!mounted) return;
      if (initialSession && isStoredSessionExpired()) {
        await supabase.auth.signOut();
        window.localStorage.removeItem(LAST_ACTIVITY_KEY);
        if (!mounted) return;
        setSession(null);
        setUser(null);
        setProfile(null);
        setSessionExpiredMessage('Session timed out after 30 minutes of inactivity. Please sign in again.');
        setLoading(false);
        return;
      }

      setSession(initialSession);
      setUser(initialSession?.user ?? null);
      if (initialSession?.user) {
        touchActivity();
        const p = await fetchProfile(initialSession.user.id);
        if (mounted) setProfile(p);
      }
      if (mounted) setLoading(false);
    });

    const {
      data: { subscription },
    } = supabase.auth.onAuthStateChange(async (_event, nextSession) => {
      if (!mounted) return;
      setSession(nextSession);
      setUser(nextSession?.user ?? null);
      if (nextSession?.user) {
        const p = await fetchProfile(nextSession.user.id);
        if (mounted) setProfile(p);
      } else {
        setProfile(null);
      }
      if (mounted) setLoading(false);
    });

    return () => {
      mounted = false;
      subscription.unsubscribe();
    };
  }, [fetchProfile, isStoredSessionExpired, touchActivity]);

  const signOut = useCallback(async () => {
    window.localStorage.removeItem(LAST_ACTIVITY_KEY);
    await supabase.auth.signOut();
    setProfile(null);
    setSession(null);
    setUser(null);
  }, []);

  useEffect(() => {
    if (!session) return;

    let timerId: number | undefined;

    const handleExpire = async () => {
      setSessionExpiredMessage('Session timed out after 30 minutes of inactivity. Please sign in again.');
      await signOut();
    };

    const scheduleTimer = () => {
      if (timerId !== undefined) {
        window.clearTimeout(timerId);
      }
      const raw = window.localStorage.getItem(LAST_ACTIVITY_KEY);
      const last = raw ? Number(raw) : Date.now();
      const elapsed = Number.isNaN(last) ? 0 : Math.max(0, Date.now() - last);
      const remaining = Math.max(0, SESSION_TIMEOUT_MS - elapsed);
      timerId = window.setTimeout(() => {
        void handleExpire();
      }, remaining);
    };

    const onActivity = () => {
      const now = Date.now();
      if (now - lastThrottleRef.current < 10_000) return;
      lastThrottleRef.current = now;
      touchActivity();
      scheduleTimer();
    };

    const onVisibilityChange = () => {
      if (document.visibilityState === 'visible') {
        if (isStoredSessionExpired()) {
          void handleExpire();
        } else {
          scheduleTimer();
        }
      }
    };

    const onStorage = (e: StorageEvent) => {
      if (e.key === LAST_ACTIVITY_KEY) {
        if (e.newValue === null || isStoredSessionExpired()) {
          void handleExpire();
        } else {
          scheduleTimer();
        }
      }
    };

    if (!window.localStorage.getItem(LAST_ACTIVITY_KEY)) {
      touchActivity();
    }
    scheduleTimer();

    const events: (keyof WindowEventMap)[] = ['mousemove', 'keydown', 'mousedown', 'touchstart', 'scroll'];
    for (const ev of events) {
      window.addEventListener(ev, onActivity, { passive: true });
    }
    document.addEventListener('visibilitychange', onVisibilityChange);
    window.addEventListener('storage', onStorage);

    return () => {
      if (timerId !== undefined) window.clearTimeout(timerId);
      for (const ev of events) {
        window.removeEventListener(ev, onActivity);
      }
      document.removeEventListener('visibilitychange', onVisibilityChange);
      window.removeEventListener('storage', onStorage);
    };
  }, [session, isStoredSessionExpired, signOut, touchActivity]);

  const signIn = async (email: string, password: string) => {
    setSessionExpiredMessage(null);
    const { data, error } = await supabase.auth.signInWithPassword({
      email: email.trim(),
      password,
    });

    if (error || !data.user) {
      return { error: error?.message ?? 'Invalid email or password.' };
    }

    const p = await fetchProfile(data.user.id);
    if (!p) {
      await supabase.auth.signOut();
      return { error: 'User profile not found. Contact your administrator.' };
    }
    if (!p.is_active) {
      await supabase.auth.signOut();
      return { error: 'Your account is deactivated. Contact your administrator.' };
    }
    if (p.role === 'parent') {
      await supabase.auth.signOut();
      return { error: 'Parents use the ParentBridge mobile app. This dashboard is for Admins and Teachers.' };
    }

    touchActivity();
    setProfile(p);
    return { error: null, role: p.role };
  };

  const sendPasswordReset = async (email: string) => {
    const { error } = await supabase.auth.resetPasswordForEmail(email.trim(), {
      redirectTo: `${window.location.origin}/login`,
    });
    return { error: error?.message ?? null };
  };

  return (
    <AuthContext.Provider
      value={{
        session,
        user,
        profile,
        loading,
        sessionExpiredMessage,
        clearSessionExpiredMessage,
        signIn,
        signOut,
        sendPasswordReset,
        refreshProfile,
      }}
    >
      {children}
    </AuthContext.Provider>
  );
};

export function useAuth(): AuthContextValue {
  const ctx = useContext(AuthContext);
  if (!ctx) {
    throw new Error('useAuth must be used within an AuthProvider');
  }
  return ctx;
}
