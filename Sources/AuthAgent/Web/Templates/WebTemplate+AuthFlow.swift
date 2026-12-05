import Foundation

extension WebTemplate {
    static let authFlow = #"""
'use client';

import { useEffect, useState } from 'react';
import styles from './auth.module.css';
import { authWords as w } from './authWords';
import { launchStep } from './authLaunch';
import type { AuthHandlers, AuthOutcome, AuthStep, CodeKind } from './authTypes';
import { AuthCode } from './AuthCode';
import { AuthDone } from './AuthDone';
import { AuthForgot } from './AuthForgot';
import { AuthNewPassword } from './AuthNewPassword';
import { AuthSignIn } from './AuthSignIn';
import { AuthSignUp } from './AuthSignUp';

export type AuthFlowProps = AuthHandlers & {
  /** The reader already signed in, as the server knows: the flow opens on its last step. */
  who?: string;
  /** An email still waiting for its code: the flow opens on the code step. */
  pendingEmail?: string;
  /** The step the flow opens on; `?step=` in the address wins. */
  start?: AuthStep;
};

// The sign-in flow: Sign In, Sign Up, the emailed code, a reset and a new password, and who is signed in. It moves
// between its own steps and never routes the site: each step calls the handler the page handed it, and a handler
// left out hides the control that would call it.
export function AuthFlow({ who: known, pendingEmail, start, ...handlers }: AuthFlowProps) {
  const { signIn, signUp, verify, resend, reset, setPassword, signOut } = handlers;
  const can = (step: AuthStep): boolean =>
    ({ signIn: !!signIn, signUp: !!signUp, code: !!verify, forgot: !!reset, newPassword: !!setPassword, done: true })[step];
  const opening: AuthStep = signIn ? 'signIn' : 'signUp';
  const first: AuthStep = known ? 'done' : pendingEmail && verify ? 'code' : start && can(start) ? start : opening;

  const [step, setStep] = useState<AuthStep>(first);
  const [email, setEmail] = useState(pendingEmail ?? '');
  const [kind, setKind] = useState<CodeKind>('signup');
  const [who, setWho] = useState(known ?? '');
  const [notice, setNotice] = useState('');

  // `?step=` is read once the page is in the browser, so the server's first paint and the browser's agree.
  useEffect(() => {
    if (known) return;
    const launched = launchStep(window.location.search);
    if (!launched || !can(launched.step)) return;
    setStep(launched.step);
    if (launched.email) setEmail(launched.email);
    if (launched.kind) setKind(launched.kind);
    // The handlers a page hands the flow do not change while it is shown.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [known]);

  function go(next: AuthStep, said = '') {
    setNotice(said);
    setStep(can(next) ? next : opening);
  }

  function arrived(outcome: AuthOutcome, said = '') {
    setWho(outcome.who ?? email);
    go(outcome.step ?? 'done', outcome.notice ?? said);
  }

  // After a new account or a reset was asked for: the code step when the flow can take a code, else back to the
  // start with what the service said.
  function codeSent(next: CodeKind, outcome: AuthOutcome, otherwise: string) {
    if (outcome.step === 'done') {
      arrived(outcome);
      return;
    }
    if (!verify) {
      go(outcome.step ?? opening, outcome.notice ?? otherwise);
      return;
    }
    setKind(next);
    go(outcome.step ?? 'code', outcome.notice ?? '');
  }

  function verified(outcome: AuthOutcome) {
    if (kind === 'recovery' && setPassword) go(outcome.step ?? 'newPassword', outcome.notice ?? '');
    else arrived(outcome);
  }

  return (
    <div className={styles.page}>
      <section className={styles.flow}>
        {step === 'signIn' && signIn ? (
          <AuthSignIn
            email={email}
            onEmail={setEmail}
            notice={notice}
            signIn={signIn}
            onSignedIn={(outcome) => arrived(outcome)}
            onSignUp={signUp ? () => go('signUp') : undefined}
            onForgot={reset ? () => go('forgot') : undefined}
          />
        ) : null}
        {step === 'signUp' && signUp ? (
          <AuthSignUp
            email={email}
            onEmail={setEmail}
            notice={notice}
            signUp={signUp}
            onSignedUp={(outcome) => codeSent('signup', outcome, `${w['code.sent']} ${email}`)}
            onSignIn={signIn ? () => go('signIn') : undefined}
          />
        ) : null}
        {step === 'code' && verify ? (
          <AuthCode
            email={email}
            kind={kind}
            notice={notice}
            verify={verify}
            resend={resend}
            onVerified={verified}
            onBack={() => go(kind === 'recovery' ? 'forgot' : 'signUp')}
          />
        ) : null}
        {step === 'forgot' && reset ? (
          <AuthForgot
            email={email}
            onEmail={setEmail}
            notice={notice}
            reset={reset}
            onSent={(outcome) => codeSent('recovery', outcome, w['forgot.sent'])}
            onBack={signIn ? () => go('signIn') : undefined}
          />
        ) : null}
        {step === 'newPassword' && setPassword ? (
          <AuthNewPassword notice={notice} setPassword={setPassword} onSet={(outcome) => arrived(outcome, w['done.passwordSet'])} />
        ) : null}
        {step === 'done' ? (
          <AuthDone
            who={who}
            notice={notice}
            signOut={signOut}
            onSignedOut={(outcome) => {
              setWho('');
              go(opening, outcome.notice ?? '');
            }}
          />
        ) : null}
      </section>
    </div>
  );
}
"""#
}
