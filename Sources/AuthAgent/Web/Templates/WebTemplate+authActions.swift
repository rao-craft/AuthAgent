import Foundation

extension WebTemplate {
    static let authActions = #"""
'use server';

import { cookies, headers } from 'next/headers';
import { authWords as w } from './authWords';
import type { AuthOutcome, CodeKind } from './authTypes';

// The server half of the sign-in flow: Supabase Auth's REST routes, called from the site's own server. The service's
// address and key are read from the server's environment by name ({{w:env.url}}, {{w:env.key}}), so no file a browser
// is handed holds either; the session is an httpOnly cookie no script in the page can read.

const ACCESS = 'auth-access';
const REFRESH = 'auth-refresh';

type Reply = { ok: boolean; status: number; body: Record<string, unknown> };

function service(): { url: string; key: string } | null {
  const url = process.env.{{w:env.url}};
  const key = process.env.{{w:env.key}};
  if (!url || !key) return null;
  return { url: url.replace(/\/+$/, ''), key };
}

async function call(path: string, options: { method?: string; body?: unknown; token?: string } = {}): Promise<Reply> {
  const found = service();
  if (!found) return { ok: false, status: 0, body: { error_code: 'unconfigured' } };
  const sent: Record<string, string> = { apikey: found.key, 'Content-Type': 'application/json' };
  if (options.token) sent.Authorization = `Bearer ${options.token}`;
  try {
    const reply = await fetch(`${found.url}/auth/v1/${path}`, {
      method: options.method ?? 'POST',
      headers: sent,
      body: options.body === undefined ? undefined : JSON.stringify(options.body),
      cache: 'no-store',
    });
    const text = await reply.text();
    let body: Record<string, unknown> = {};
    try {
      body = text ? (JSON.parse(text) as Record<string, unknown>) : {};
    } catch {
      body = {};
    }
    return { ok: reply.ok, status: reply.status, body };
  } catch {
    return { ok: false, status: 0, body: { error_code: 'unreachable' } };
  }
}

// What a refusal says to a reader: the flow's own words for what the service means, never its codes.
function said(reply: Reply, otherwise: string): string {
  const code = String(reply.body.error_code ?? reply.body.error ?? '');
  const message = String(reply.body.msg ?? reply.body.error_description ?? reply.body.message ?? '');
  if (/email not confirmed/i.test(message)) return w['error.unconfirmed'];
  switch (code) {
    case 'invalid_credentials':
    case 'invalid_grant':
      return w['error.credentials'];
    case 'user_already_exists':
    case 'email_exists':
      return w['error.taken'];
    case 'otp_expired':
    case 'otp_disabled':
      return w['error.code'];
    case 'weak_password':
      return message || w['error.weak'];
    case 'email_not_confirmed':
      return w['error.unconfirmed'];
    case 'over_request_rate_limit':
    case 'over_email_send_rate_limit':
      return w['error.rate'];
    case 'unconfigured':
    case 'unreachable':
      return w['error.reach'];
    case 'bad_jwt':
    case 'session_not_found':
      return w['error.session'];
  }
  if (reply.status === 429) return w['error.rate'];
  if (reply.status === 0 || reply.status >= 500) return w['error.reach'];
  return otherwise;
}

// A session the service answered, kept as httpOnly cookies; answers the email it is for.
async function keep(body: Record<string, unknown>): Promise<string | undefined> {
  const access = typeof body.access_token === 'string' ? body.access_token : '';
  if (!access) return undefined;
  const refresh = typeof body.refresh_token === 'string' ? body.refresh_token : '';
  const seconds = typeof body.expires_in === 'number' ? body.expires_in : 3600;
  const secure = (await headers()).get('x-forwarded-proto') === 'https';
  const jar = await cookies();
  jar.set(ACCESS, access, { httpOnly: true, sameSite: 'lax', secure, path: '/', maxAge: seconds });
  if (refresh) jar.set(REFRESH, refresh, { httpOnly: true, sameSite: 'lax', secure, path: '/', maxAge: 60 * 60 * 24 * 30 });
  const user = body.user as { email?: unknown } | undefined;
  return typeof user?.email === 'string' ? user.email : undefined;
}

export async function signIn(email: string, password: string): Promise<AuthOutcome> {
  const reply = await call('token?grant_type=password', { body: { email, password } });
  if (!reply.ok) return { error: said(reply, w['error.credentials']) };
  return { who: (await keep(reply.body)) ?? email };
}

export async function signUp(email: string, password: string): Promise<AuthOutcome> {
  const reply = await call('signup', { body: { email, password } });
  if (!reply.ok) return { error: said(reply, w['error.reach']) };
  // A service that confirms accounts by itself answers a session at once.
  const who = await keep(reply.body);
  return who ? { who, step: 'done' } : {};
}

export async function verify(email: string, code: string, kind: CodeKind): Promise<AuthOutcome> {
  const reply = await call('verify', { body: { type: kind, email, token: code } });
  if (!reply.ok) return { error: said(reply, w['error.code']) };
  return { who: (await keep(reply.body)) ?? email };
}

export async function resend(email: string, kind: CodeKind): Promise<AuthOutcome> {
  const reply = kind === 'recovery' ? await call('recover', { body: { email } }) : await call('resend', { body: { type: 'signup', email } });
  if (!reply.ok) return { error: said(reply, w['error.reach']) };
  return { notice: w['code.resent'] };
}

export async function reset(email: string): Promise<AuthOutcome> {
  const reply = await call('recover', { body: { email } });
  if (!reply.ok) return { error: said(reply, w['error.reach']) };
  return {};
}

export async function setPassword(password: string): Promise<AuthOutcome> {
  const token = (await cookies()).get(ACCESS)?.value;
  if (!token) return { error: w['error.session'] };
  const reply = await call('user', { method: 'PUT', body: { password }, token });
  if (!reply.ok) return { error: said(reply, w['error.reach']) };
  return { who: typeof reply.body.email === 'string' ? reply.body.email : undefined };
}

export async function signOut(): Promise<AuthOutcome> {
  const jar = await cookies();
  const token = jar.get(ACCESS)?.value;
  if (token) await call('logout', { token });
  jar.delete(ACCESS);
  jar.delete(REFRESH);
  return {};
}

/** The email of the reader this request's session is for, or null: for a page to open the flow on its last step. */
export async function currentUser(): Promise<string | null> {
  const token = (await cookies()).get(ACCESS)?.value;
  if (!token) return null;
  const reply = await call('user', { method: 'GET', token });
  if (!reply.ok) return null;
  return typeof reply.body.email === 'string' ? reply.body.email : null;
}
"""#
}
