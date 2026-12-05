//  WHAT: What a web call writes: every part of the flow by name, file, kind and where its text comes from, in the
//        order a page is built from them; then each made for a call, its components renamed with the prefix.
//  PIN:  THE WHOLE FLOW, EVERY CALL, as for SwiftUI: a step a page does not wire is left out by its handler being
//        missing, never by its file; the server half is written only on `backend = supabase`.
//  PIN:  THE PREFIX TOUCHES THE COMPONENTS ONLY. The support files keep their names inside the flow's own folder.

import Foundation

enum WebPlan {
    static let root = "AuthFlow"

    enum Source: Sendable, Equatable {
        case template(String)
        case words
        case launch
        case look
    }

    struct Part: Sendable, Equatable {
        let name: String
        let file: String
        let kind: AuthPart.Kind
        let source: Source
    }

    /// The components the prefix renames, as the templates name them.
    static let components = ["AuthFlow", "AuthSignIn", "AuthSignUp", "AuthCode", "AuthForgot", "AuthNewPassword", "AuthDone",
                             "AuthField", "AuthButton", "AuthNote", "AuthMark"]

    static func parts(backend: Bool) -> [Part] {
        var parts: [Part] = [
            Part(name: "AuthFlow", file: "AuthFlow.tsx", kind: .component, source: .template(WebTemplate.authFlow)),
            Part(name: "AuthSignIn", file: "AuthSignIn.tsx", kind: .component, source: .template(WebTemplate.authSignIn)),
            Part(name: "AuthSignUp", file: "AuthSignUp.tsx", kind: .component, source: .template(WebTemplate.authSignUp)),
            Part(name: "AuthCode", file: "AuthCode.tsx", kind: .component, source: .template(WebTemplate.authCode)),
            Part(name: "AuthForgot", file: "AuthForgot.tsx", kind: .component, source: .template(WebTemplate.authForgot)),
            Part(name: "AuthNewPassword", file: "AuthNewPassword.tsx", kind: .component, source: .template(WebTemplate.authNewPassword)),
            Part(name: "AuthDone", file: "AuthDone.tsx", kind: .component, source: .template(WebTemplate.authDone)),
            Part(name: "AuthField", file: "AuthField.tsx", kind: .component, source: .template(WebTemplate.authField)),
            Part(name: "AuthButton", file: "AuthButton.tsx", kind: .component, source: .template(WebTemplate.authButton)),
            Part(name: "AuthNote", file: "AuthNote.tsx", kind: .component, source: .template(WebTemplate.authNote)),
            Part(name: "AuthMark", file: "AuthMark.tsx", kind: .component, source: .template(WebTemplate.authMark)),
            Part(name: "useAuthSubmit", file: "useAuthSubmit.ts", kind: .support, source: .template(WebTemplate.useAuthSubmit)),
            Part(name: "authTypes", file: "authTypes.ts", kind: .support, source: .template(WebTemplate.authTypes)),
            Part(name: "authWords", file: "authWords.ts", kind: .support, source: .words),
            Part(name: "authLaunch", file: "authLaunch.ts", kind: .support, source: .launch),
            Part(name: "auth.module.css", file: "auth.module.css", kind: .support, source: .look),
        ]
        if backend {
            parts.append(Part(name: "authActions", file: "authActions.ts", kind: .action, source: .template(WebTemplate.authActions)))
        }
        return parts
    }

    static func files(for call: WebCall) throws -> [AuthFile] {
        let flags = call.flags
        let values = call.values
        return try parts(backend: call.backend).map { part in
            let text: String
            switch part.source {
            case .template(let source):
                let renamed = TemplateRender.prefixing(source, names: components, prefix: call.prefix)
                text = try TemplateRender.render(renamed, flags: flags, values: values)
            case .words: text = WebWordsEmitter.emit(call)
            case .launch: text = WebLaunchEmitter.emit(call)
            case .look: text = WebLookEmitter.emit(call)
            }
            let renamed = components.contains(part.name)
            let name = renamed ? call.prefix + part.name : part.name
            let file = renamed ? call.prefix + part.file : part.file
            return AuthFile(name: name, file: file, kind: part.kind, text: text)
        }
    }
}
