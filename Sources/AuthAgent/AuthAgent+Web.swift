//  WHAT: A web call written: the lines read for the web, every file of the flow made, staged, checked by the
//        project's TypeScript and landed as one; and the answer: the files, the root component's props, the page that
//        shows it (with relative imports from where the page goes), the `?step=` names and the notes.
//  PIN:  NO KEY IN AN ANSWER OR A FILE. The server half reads its two variables by the names the call gave; the
//        answer and the notes name them, never a value.

import Foundation
import GraniteAgents

extension AuthAgent {
    static let webGuide = """
        For a website, `"target": "web"` writes the same flow as React for a Next site (the App Router) into `into` \
        (components/auth, or src/components/auth when the site keeps its app in src/app): AuthFlow.tsx, the client \
        component a page shows, which holds the step, with AuthSignIn, AuthSignUp, AuthCode (the emailed code, sent by \
        itself once its last digit is in), AuthForgot, AuthNewPassword (asked for after a reset code), AuthDone (who is \
        signed in), AuthField, AuthButton, AuthNote and AuthMark, beside authTypes.ts, authWords.ts (every word), \
        authLaunch.ts (`?step=` in the address), useAuthSubmit.ts and auth.module.css. Its handlers are props, as the \
        SwiftUI flow's are closures: signIn, signUp, verify(email, code, kind), resend, reset, setPassword and signOut; \
        each answers {error?, notice?, step?, who?} and never throws, and one left out hides its control. With \
        `"backend": "supabase"` it also writes authActions.ts, the server half ('use server'), calling Supabase Auth's \
        REST routes from the site's own server and keeping the session in an httpOnly cookie; it reads the service's \
        address and key from the server's environment by the names in `env` (`url = AUTH_URL`, `key = \
        AUTH_ANON_KEY`; SUPABASE_URL and SUPABASE_ANON_KEY when left out), never their values. The answer's `body` is \
        the page for app/sign-in/page.tsx, importing the flow and the actions by relative path: write it, and link to \
        /sign-in from the site's own header. On the web a `look` line maps a role to a CSS value (`accent = \
        var(--brand)`, `titleFace = var(--font-display)`); the roles: \(WebLookRoles.all.map(\.name).joined(separator: ", ")); \
        a role left out keeps the site's own colour and type, and its --accent, --accent-text and --leaf tokens \
        where it has them. `mark` is a picture's address (`/mark.svg`) or a few words, and none when left out. The \
        web reads two tuning keys, code.length and password.minimum, and has words of its own beside the keys above: \
        \(WebStringKeys.extra.map(\.key).joined(separator: ", ")). Its TSX is checked by the project's own \
        TypeScript before anything lands, so the site's packages must be installed (`npm install`). Example: \
        {"target": "web", "backend": "supabase", "env": ["url = AUTH_URL", "key = AUTH_ANON_KEY"], "strings": \
        ["signIn.title = \\"Welcome back to Tidepool\\""], "launch": ["join = signUp"]}.
        """

    /// The whole web call: the lines read, every file made, staged, checked and written.
    static func writeWeb(_ input: Input, note: @Sendable (String) -> Void, yield: (AuthFrame) -> Void) throws -> AuthResult {
        let files = AgentFiles(directory: input.directory)
        let call = try WebCall.read(input, root: files.root)
        let folder = files.resolve(call.into)
        let made = try WebPlan.files(for: call)
        let lines = [input.look, input.strings, input.tuning, input.launch, input.env].reduce(0) { $0 + ($1?.count ?? 0) }
        yield(.read(lines: lines, files: made.count))
        note("writing the sign-in flow for the web, \(made.count) files, into \(files.relative(folder))")

        let planned = made.map { (url: folder.appendingPathComponent($0.file), text: $0.text) }
        var before: [String: String] = [:]
        for file in planned {
            if let text = try? String(contentsOf: file.url, encoding: .utf8) { before[file.url.path] = text }
        }
        let written = try files.write(planned)
        note("wrote \(written.count) files")

        var items: [AgentMade] = []
        for (file, path) in zip(made, written) {
            let state: AgentMade.State = before[path].map { $0 == file.text ? .unchanged : .rewritten } ?? .written
            items.append(AgentMade(kind: file.kind.rawValue, name: file.name, path: path, state: state))
        }
        let root = call.prefix + WebPlan.root
        let page = pageFolder(files.root)
        return AuthResult(path: written.first, paths: written, views: made.filter { $0.kind == .component }.map(\.name),
                          initializers: [webInitializer(root)], body: webBody(call, root: root, page: files.root.appendingPathComponent(page), folder: folder),
                          destinations: call.launch.map(\.destination), notes: webNotes(call, root: root, page: page),
                          made: items, expected: made.map { AgentExpected(kind: $0.kind.rawValue, name: $0.name) })
    }

    /// Where the sign-in page goes: the site's app folder (`app`, or `src/app` when the site keeps it there), then
    /// `sign-in`.
    static func pageFolder(_ root: URL) -> String {
        let manager = FileManager.default
        let source = manager.fileExists(atPath: root.appendingPathComponent("src/app").path)
            && !manager.fileExists(atPath: root.appendingPathComponent("app").path)
        return (source ? "src/app" : "app") + "/sign-in"
    }

    /// The root component's props, as a line.
    static func webInitializer(_ root: String) -> String {
        "<\(root) who?: string, pendingEmail?: string, start?: AuthStep, "
            + "signIn?: (email, password) => Promise<AuthOutcome>, signUp?: (email, password) => Promise<AuthOutcome>, "
            + "verify?: (email, code, kind: 'signup' | 'recovery') => Promise<AuthOutcome>, resend?: (email, kind) => Promise<AuthOutcome>, "
            + "reset?: (email) => Promise<AuthOutcome>, setPassword?: (password) => Promise<AuthOutcome>, signOut?: () => Promise<AuthOutcome> />"
    }

    /// The page that shows the flow, with its imports written from where the page goes to where the flow went.
    static func webBody(_ call: WebCall, root: String, page: URL, folder: URL) -> String {
        let path = relativePath(from: page, to: folder)
        let handlers = ["signIn", "signUp", "verify", "resend", "reset", "setPassword", "signOut"]
        let props = handlers.map { call.backend ? "        \($0)={\($0)}" : "        \($0)={account.\($0)}" }.joined(separator: "\n")
        if call.backend {
            return """
            import { \(root) } from '\(path)/\(root)';
            import { currentUser, resend, reset, setPassword, signIn, signOut, signUp, verify } from '\(path)/authActions';

            // Sign in: the flow, opened on its last step for a reader already signed in.
            export default async function SignInPage() {
              const who = await currentUser();
              return (
                <main>
                  <\(root)
                    who={who ?? undefined}
            \(props)
                  />
                </main>
              );
            }

            """
        }
        return """
        import { \(root) } from '\(path)/\(root)';
        import { account } from '../lib/account'; // the site's own account service: each handler answers {error?, notice?, step?, who?}

        export default function SignInPage() {
          return (
            <main>
              <\(root)
        \(props)
              />
            </main>
          );
        }

        """
    }

    /// `target` as a path from `base`, both folders: `../../components/auth`. Only `..` is resolved: a standardized URL
    /// drops `/private` from a folder that exists and keeps it on one that does not yet (the page's), and the two
    /// would no longer share their head.
    static func relativePath(from base: URL, to target: URL) -> String {
        let from = AgentFiles.resolvingParents(base.path).split(separator: "/").map(String.init)
        let to = AgentFiles.resolvingParents(target.path).split(separator: "/").map(String.init)
        var shared = 0
        while shared < from.count, shared < to.count, from[shared] == to[shared] { shared += 1 }
        let up = Array(repeating: "..", count: from.count - shared)
        let down = Array(to[shared...])
        let parts = up + down
        if parts.isEmpty { return "." }
        return up.isEmpty ? "./" + parts.joined(separator: "/") : parts.joined(separator: "/")
    }

    /// What the site has to provide or do for what this call wrote, one sentence each.
    static func webNotes(_ call: WebCall, root: String, page: String) -> [String] {
        var notes = ["Write `body` as \(page)/page.tsx and link to /sign-in from the site's own header; \(root) moves between its own steps and never routes the site."]
        if call.backend {
            notes.append("The server half (authActions.ts) reads \(call.env.url) and \(call.env.key) from the server's environment by name "
                + "(.env.local where the site runs, never committed); no file a browser is handed holds either, and the session is an httpOnly cookie.")
        } else {
            notes.append("Hand \(root) the site's own handlers: each answers {error?, notice?, step?, who?} and never throws; "
                + "one left out hides the control that would call it. `backend = supabase` writes a server half that does this for Supabase Auth.")
        }
        let names = ["signIn", "signUp", "forgot"] + call.launch.map(\.destination)
        notes.append("`/sign-in?step=<name>` opens the flow on a step: " + names.map { "`\($0)`" }.joined(separator: ", ") + ".")
        let tokens = call.look.values.flatMap { value -> [String] in
            guard let pattern = try? NSRegularExpression(pattern: #"var\((--[A-Za-z0-9_-]+)"#) else { return [] }
            return pattern.matches(in: value, range: NSRange(value.startIndex..., in: value))
                .compactMap { Range($0.range(at: 1), in: value).map { String(value[$0]) } }
        }
        let distinct = Array(Set(tokens)).sorted()
        if !distinct.isEmpty {
            notes.append("auth.module.css reads the site's own " + distinct.map { "`\($0)`" }.joined(separator: ", ") + ": each must be defined where the page can see it.")
        }
        notes.append("Its colours and faces are the site's own: its --accent, --accent-text and --leaf where it has them, and the page's colour and type around the flow otherwise.")
        return notes
    }
}
