//  WHAT: `authLaunch.ts`: the step the flow opens on for `?step=` in the address, by the step's own name (signIn,
//        signUp, forgot) or by a name the call's launch lines gave it (`join = signUp` opens Sign Up for `?step=join`).
//        The web's stand-in for SwiftUI's `-destination`.

import Foundation

enum WebLaunchEmitter {
    static func emit(_ call: WebCall) -> String {
        var entries = [
            "  signIn: { step: 'signIn' },",
            "  signUp: { step: 'signUp' },",
            "  forgot: { step: 'forgot' },",
        ]
        for state in call.launch {
            let key = WebWordsEmitter.json(state.destination)
            switch state.step {
            case .signIn: entries.append("  \(key): { step: 'signIn' },")
            case .signUp: entries.append("  \(key): { step: 'signUp' },")
            case .forgot: entries.append("  \(key): { step: 'forgot' },")
            case .code(let email, let reset):
                let kind = reset ? "'recovery'" : "'signup'"
                let address = email.map { ", email: \(WebWordsEmitter.json($0))" } ?? ""
                entries.append("  \(key): { step: 'code', kind: \(kind)\(address) },")
            }
        }
        return """
        import type { AuthStep, CodeKind } from './authTypes';

        type Launch = { step: AuthStep; email?: string; kind?: CodeKind };

        // Where the flow opens for `?step=` in the address: a step by its own name, or by a name the site gave it.
        const named: Record<string, Launch> = {
        \(entries.joined(separator: "\n"))
        };

        export function launchStep(search: string): Launch | null {
          const params = new URLSearchParams(search);
          const name = params.get('step');
          if (!name || !Object.prototype.hasOwnProperty.call(named, name)) return null;
          const found = named[name];
          if (!found) return null;
          const email = params.get('email');
          return email && found.step === 'code' ? { ...found, email } : found;
        }

        """
    }
}
