import Foundation

extension WebTemplate {
    static let authCode = #"""
'use client';

import { useState, type FormEvent } from 'react';
import styles from './auth.module.css';
import { authTuning, authWords as w } from './authWords';
import { AuthButton } from './AuthButton';
import { AuthField } from './AuthField';
import { AuthNote } from './AuthNote';
import { useAuthSubmit } from './useAuthSubmit';
import type { AuthOutcome, CodeKind } from './authTypes';

type Props = {
  email: string;
  kind: CodeKind;
  notice?: string;
  verify: (email: string, code: string, kind: CodeKind) => Promise<AuthOutcome>;
  onVerified: (outcome: AuthOutcome) => void;
  resend?: (email: string, kind: CodeKind) => Promise<AuthOutcome>;
  onBack: () => void;
};

// The emailed code: digits only, sent by itself once the last one is in. A code the service refuses is cleared, so
// the next one is typed fresh.
export function AuthCode({ email, kind, notice, verify, onVerified, resend, onBack }: Props) {
  const [code, setCode] = useState('');
  const [said, setSaid] = useState(notice ?? '');
  const checking = useAuthSubmit();
  const sending = useAuthSubmit();

  function check(value: string) {
    void checking.submit(() => verify(email, value, kind), onVerified, () => setCode(''));
  }

  function typed(value: string) {
    const digits = value.replace(/\D/g, '').slice(0, authTuning.codeLength);
    setCode(digits);
    if (digits.length === authTuning.codeLength) check(digits);
  }

  function send(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (code.length === authTuning.codeLength) check(code);
  }

  function again() {
    if (!resend) return;
    void sending.submit(() => resend(email, kind), (outcome) => setSaid(outcome.notice ?? w['code.resent']));
  }

  const recovery = kind === 'recovery';
  return (
    <form className={styles.form} onSubmit={send}>
      <h1 className={styles.title}>{recovery ? w['code.resetTitle'] : w['code.title']}</h1>
      <p className={styles.subtitle}>
        {w['code.sent']}
        <br />
        <strong className={styles.email}>{email}</strong>
      </p>
      <AuthField
        label={w['code.placeholder']}
        name="code"
        autoComplete="one-time-code"
        inputMode="numeric"
        pattern="[0-9]*"
        maxLength={authTuning.codeLength}
        value={code}
        onChange={typed}
        readOnly={checking.pending}
        autoFocus
      />
      <p className={styles.hint}>{w['code.hint']}</p>
      <AuthNote error={checking.error || sending.error} notice={said} />
      <AuthButton pending={checking.pending}>{recovery ? w['code.resetButton'] : w['code.button']}</AuthButton>
      <div className={styles.links}>
        {resend ? (
          <button className={styles.link} type="button" onClick={again} disabled={sending.pending}>
            {w['code.resend']}
          </button>
        ) : null}
        <button className={styles.link} type="button" onClick={onBack}>
          {w['code.back']}
        </button>
      </div>
    </form>
  );
}
"""#
}
