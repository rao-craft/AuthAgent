import Foundation

extension WebTemplate {
    static let authButton = #"""
'use client';

import styles from './auth.module.css';

type Props = {
  children: string;
  pending?: boolean;
};

// The form's one button: outlined in the ink, and turning while its handler answers.
export function AuthButton({ children, pending = false }: Props) {
  return (
    <button className={styles.button} type="submit" disabled={pending} aria-busy={pending || undefined}>
      {pending ? <span className={styles.spinner} aria-hidden="true" /> : null}
      <span>{children}</span>
    </button>
  );
}
"""#
}
