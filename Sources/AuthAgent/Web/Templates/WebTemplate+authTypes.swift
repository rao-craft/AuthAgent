import Foundation

extension WebTemplate {
    static let authTypes = #"""
// The sign-in flow's steps, what a handler answers, and the handlers a page hands the flow.

/** Where the flow is: each step is one screen. */
export type AuthStep = 'signIn' | 'signUp' | 'code' | 'forgot' | 'newPassword' | 'done';

/** What an emailed code confirms: a new account, or a password reset. */
export type CodeKind = 'signup' | 'recovery';

/**
 * What a handler answers. It never throws: what went wrong comes back as `error`, in words a reader can act on, and
 * the flow shows it under the fields. `step` moves the flow somewhere other than where it would go; `who` is the
 * email signed in.
 */
export type AuthOutcome = {
  error?: string;
  notice?: string;
  step?: AuthStep;
  who?: string;
};

/** The site's account service, one handler a step. A handler left out hides the control that would call it. */
export type AuthHandlers = {
  signIn?: (email: string, password: string) => Promise<AuthOutcome>;
  signUp?: (email: string, password: string) => Promise<AuthOutcome>;
  verify?: (email: string, code: string, kind: CodeKind) => Promise<AuthOutcome>;
  resend?: (email: string, kind: CodeKind) => Promise<AuthOutcome>;
  reset?: (email: string) => Promise<AuthOutcome>;
  setPassword?: (password: string) => Promise<AuthOutcome>;
  signOut?: () => Promise<AuthOutcome>;
};
"""#
}
