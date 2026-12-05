import Foundation

extension WebTemplate {
    static let authNewPassword = #"""
'use client';

import { useState, type FormEvent } from 'react';
import styles from './auth.module.css';
import { authTuning, authWords as w } from './authWords';
import { AuthButton } from './AuthButton';
import { AuthField } from './AuthField';
import { AuthNote } from './AuthNote';
import { useAuthSubmit } from './useAuthSubmit';
import type { AuthOutcome } from './authTypes';

type Props = {
  notice?: string;
  setPassword: (password: string) => Promise<AuthOutcome>;
  onSet: (outcome: AuthOutcome) => void;
};

// After a reset code: the new password, typed twice.
export function AuthNewPassword({ notice, setPassword, onSet }: Props) {
  const [password, choose] = useState('');
  const [confirm, setConfirm] = useState('');
  const { pending, error, setError, submit } = useAuthSubmit();
  const mismatch = confirm.length > 0 && confirm !== password;

  function send(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (password !== confirm) {
      setError(w['signUp.mismatch']);
      return;
    }
    void submit(() => setPassword(password), onSet);
  }

  return (
    <form className={styles.form} onSubmit={send}>
      <h1 className={styles.title}>{w['newPassword.title']}</h1>
      <p className={styles.subtitle}>{w['newPassword.subtitle']}</p>
      <AuthField
        label={w['newPassword.password']}
        type="password"
        name="new-password"
        autoComplete="new-password"
        minLength={authTuning.passwordMinimum}
        value={password}
        onChange={choose}
        readOnly={pending}
        autoFocus
      />
      <AuthField
        label={w['newPassword.confirm']}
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
      <AuthButton pending={pending}>{w['newPassword.button']}</AuthButton>
    </form>
  );
}
"""#
}
