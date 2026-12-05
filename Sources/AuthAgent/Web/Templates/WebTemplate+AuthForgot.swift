import Foundation

extension WebTemplate {
    static let authForgot = #"""
'use client';

import { type FormEvent } from 'react';
import styles from './auth.module.css';
import { authWords as w } from './authWords';
import { AuthButton } from './AuthButton';
import { AuthField } from './AuthField';
import { AuthNote } from './AuthNote';
import { useAuthSubmit } from './useAuthSubmit';
import type { AuthOutcome } from './authTypes';

type Props = {
  email: string;
  onEmail: (email: string) => void;
  notice?: string;
  reset: (email: string) => Promise<AuthOutcome>;
  onSent: (outcome: AuthOutcome) => void;
  onBack?: () => void;
};

// A reset: the email alone, and a code sent to it.
export function AuthForgot({ email, onEmail, notice, reset, onSent, onBack }: Props) {
  const { pending, error, submit } = useAuthSubmit();

  function send(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    void submit(() => reset(email.trim()), onSent);
  }

  return (
    <form className={styles.form} onSubmit={send}>
      <h1 className={styles.title}>{w['forgot.title']}</h1>
      <p className={styles.subtitle}>{w['forgot.instruction']}</p>
      <AuthField label={w['email']} type="email" name="email" autoComplete="email" value={email} onChange={onEmail} readOnly={pending} autoFocus />
      <AuthNote error={error} notice={error ? undefined : notice} />
      <AuthButton pending={pending}>{w['forgot.button']}</AuthButton>
      {onBack ? (
        <button className={styles.link} type="button" onClick={onBack}>
          {w['forgot.back']}
        </button>
      ) : null}
    </form>
  );
}
"""#
}
