import Foundation

extension WebTemplate {
    static let authSignIn = #"""
'use client';

import { useState, type FormEvent } from 'react';
import styles from './auth.module.css';
//@if signIn.check
import { authTuning, authWords as w } from './authWords';
//@else
import { authWords as w } from './authWords';
//@endif
import { AuthButton } from './AuthButton';
import { AuthField } from './AuthField';
import { AuthMark } from './AuthMark';
import { AuthNote } from './AuthNote';
import { useAuthSubmit } from './useAuthSubmit';
import type { AuthOutcome } from './authTypes';

type Props = {
  email: string;
  onEmail: (email: string) => void;
  notice?: string;
  signIn: (email: string, password: string) => Promise<AuthOutcome>;
  onSignedIn: (outcome: AuthOutcome) => void;
  onSignUp?: () => void;
  onForgot?: () => void;
};

// Sign In: an email and a password. A pair the service refuses is said under the fields, and nothing else changes.
export function AuthSignIn({ email, onEmail, notice, signIn, onSignedIn, onSignUp, onForgot }: Props) {
  const [password, setPassword] = useState('');
  const { pending, error, setError, submit } = useAuthSubmit();

  function send(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
//@if signIn.check
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.trim()) || password.length < authTuning.passwordMinimum) {
      setError(w['signIn.refused'] + w['signIn.invalid']);
      return;
    }
//@endif
    void submit(
      async () => {
        const outcome = await signIn(email.trim(), password);
        return outcome.error ? { ...outcome, error: w['signIn.refused'] + outcome.error } : outcome;
      },
      (outcome) => {
        setPassword('');
        onSignedIn(outcome);
      },
    );
  }

  return (
    <form className={styles.form} onSubmit={send}>
      <AuthMark />
      <h1 className={styles.title}>{w['signIn.title']}</h1>
      <p className={styles.subtitle}>{w['signIn.subtitle']}</p>
      <AuthField label={w['email']} type="email" name="email" autoComplete="email" value={email} onChange={onEmail} readOnly={pending} />
      <AuthField
        label={w['signIn.password']}
        type="password"
        name="password"
        autoComplete="current-password"
        value={password}
        onChange={setPassword}
        readOnly={pending}
      />
      {onForgot ? (
        <button className={styles.link} type="button" onClick={onForgot}>
          {w['signIn.forgot']}
        </button>
      ) : null}
      <AuthNote error={error} notice={error ? undefined : notice} />
      <AuthButton pending={pending}>{w['signIn.button']}</AuthButton>
      {onSignUp ? (
        <p className={styles.footer}>
          {w['signIn.footer']}{' '}
          <button className={styles.footerLink} type="button" onClick={onSignUp}>
            {w['signIn.footerLink']}
          </button>
        </p>
      ) : null}
    </form>
  );
}
"""#
}
