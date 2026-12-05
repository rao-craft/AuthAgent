import Foundation

extension WebTemplate {
    static let useAuthSubmit = #"""
import { useRef, useState } from 'react';
import { authWords } from './authWords';
import type { AuthOutcome } from './authTypes';

// One submission at a time: pending while its handler answers, and what went wrong kept to show under the fields. A
// handler that throws all the same (the site's server out of reach) reads as the service out of reach.
export function useAuthSubmit() {
  const [pending, setPending] = useState(false);
  const [error, setError] = useState('');
  const busy = useRef(false);

  async function submit(
    work: () => Promise<AuthOutcome>,
    moved: (outcome: AuthOutcome) => void,
    failed?: (outcome: AuthOutcome) => void,
  ) {
    if (busy.current) return;
    busy.current = true;
    setPending(true);
    setError('');
    let outcome: AuthOutcome;
    try {
      outcome = (await work()) ?? {};
    } catch {
      outcome = { error: authWords['error.reach'] };
    }
    busy.current = false;
    setPending(false);
    if (outcome.error) {
      setError(outcome.error);
      failed?.(outcome);
    } else {
      moved(outcome);
    }
  }

  return { pending, error, setError, submit };
}
"""#
}
