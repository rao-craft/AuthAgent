import Foundation

extension WebTemplate {
    static let authDone = #"""
'use client';

import { type FormEvent } from 'react';
import styles from './auth.module.css';
import { authWords as w } from './authWords';
import { AuthButton } from './AuthButton';
import { AuthNote } from './AuthNote';
import { useAuthSubmit } from './useAuthSubmit';
import type { AuthOutcome } from './authTypes';

type Props = {
  who: string;
  notice?: string;
  signOut?: () => Promise<AuthOutcome>;
  onSignedOut: (outcome: AuthOutcome) => void;
};

// The last step: who is signed in, and a way out when the flow has one.
export function AuthDone({ who, notice, signOut, onSignedOut }: Props) {
  const { pending, error, submit } = useAuthSubmit();

  function leave(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (signOut) void submit(signOut, onSignedOut);
  }

  return (
    <form className={styles.form} onSubmit={leave}>
      <h1 className={styles.title}>{w['done.title']}</h1>
      {who ? (
        <p className={styles.subtitle}>
          {w['done.who']} <strong className={styles.email}>{who}</strong>
        </p>
      ) : null}
      <AuthNote error={error} notice={notice} />
      {signOut ? <AuthButton pending={pending}>{w['done.signOut']}</AuthButton> : null}
    </form>
  );
}
"""#
}
