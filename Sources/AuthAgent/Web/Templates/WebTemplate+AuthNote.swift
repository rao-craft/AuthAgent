import Foundation

extension WebTemplate {
    static let authNote = #"""
import styles from './auth.module.css';

type Props = {
  error?: string;
  notice?: string;
};

// The line under the fields: what went wrong is an alert, anything else is said politely.
export function AuthNote({ error, notice }: Props) {
  if (error) {
    return (
      <p className={styles.error} role="alert">
        {error}
      </p>
    );
  }
  if (notice) {
    return (
      <p className={styles.notice} role="status">
        {notice}
      </p>
    );
  }
  return null;
}
"""#
}
