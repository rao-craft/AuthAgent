import Foundation

extension WebTemplate {
    static let authSignUp = #"""
'use client';

import { useState, type FormEvent } from 'react';
import styles from './auth.module.css';
import { authTuning, authWords as w } from './authWords';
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
  signUp: (email: string, password: string) => Promise<AuthOutcome>;
  onSignedUp: (outcome: AuthOutcome) => void;
  onSignIn?: () => void;
};

// Sign Up: an email and a password typed twice; the two must match before anything is sent.
export function AuthSignUp({ email, onEmail, notice, signUp, onSignedUp, onSignIn }: Props) {
  const [password, setPassword] = useState('');
  const [confirm, setConfirm] = useState('');
  const { pending, error, setError, submit } = useAuthSubmit();
  const mismatch = confirm.length > 0 && confirm !== password;

  function send(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (password !== confirm) {
      setError(w['signUp.mismatch']);
      return;
    }
    void submit(() => signUp(email.trim(), password), onSignedUp);
  }

  return (
    <form className={styles.form} onSubmit={send}>
      <AuthMark />
      <h1 className={styles.title}>{w['signUp.title']}</h1>
      <p className={styles.subtitle}>{w['signUp.subtitle']}</p>
      <AuthField label={w['email']} type="email" name="email" autoComplete="email" value={email} onChange={onEmail} readOnly={pending} autoFocus />
      <AuthField
        label={w['signUp.password']}
        type="password"
        name="new-password"
        autoComplete="new-password"
        minLength={authTuning.passwordMinimum}
        value={password}
        onChange={setPassword}
        readOnly={pending}
      />
      <AuthField
        label={w['signUp.confirm']}
        type="password"
        name="confirm-password"
        autoComplete="new-password"
        minLength={authTuning.passwordMinimum}
        value={confirm}
        onChange={setConfirm}
        readOnly={pending}
        invalid={mismatch}
      />
      {mismatch && !error ? <p className={styles.hint}>{w['signUp.mismatch']}</p> : null}
      <AuthNote error={error} notice={error ? undefined : notice} />
      <AuthButton pending={pending}>{w['signUp.button']}</AuthButton>
      {onSignIn ? (
        <p className={styles.footer}>
          {w['signUp.footer']}{' '}
          <button className={styles.footerLink} type="button" onClick={onSignIn}>
            {w['signUp.footerLink']}
          </button>
        </p>
      ) : null}
    </form>
  );
}
"""#
}
