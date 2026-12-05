import Foundation

extension WebTemplate {
    static let authField = #"""
'use client';

import { useId } from 'react';
import styles from './auth.module.css';

type Props = {
  label: string;
  name: string;
  autoComplete: string;
  value: string;
  onChange: (value: string) => void;
  type?: 'email' | 'password' | 'text';
  readOnly?: boolean;
  invalid?: boolean;
  minLength?: number;
  maxLength?: number;
  inputMode?: 'numeric' | 'email' | 'text';
  pattern?: string;
  autoFocus?: boolean;
};

// One labelled field: its words above, a line under, and the line marked while what it holds is wrong. While its
// form is sending it is read-only, never disabled, so what was typed stays in view.
export function AuthField({ label, type = 'text', value, onChange, invalid = false, ...rest }: Props) {
  const id = useId();
  return (
    <div className={styles.field}>
      <label className={styles.label} htmlFor={id}>
        {label}
      </label>
      <input
        id={id}
        className={invalid ? `${styles.input} ${styles.inputWrong}` : styles.input}
        type={type}
        value={value}
        onChange={(event) => onChange(event.target.value)}
        aria-invalid={invalid || undefined}
        required
        {...rest}
      />
    </div>
  );
}
"""#
}
