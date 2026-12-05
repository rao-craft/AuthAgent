import Foundation
import GraniteAgents
import XCTest
@testable import AuthAgent

/// The web flow as a call makes it: the files and what they say, the lines refused, the server half's names, the look
/// a call maps, the prefix, the page's imports; and, with `WEB_MODULES`, every combination parsed by TypeScript and a
/// call landed in a site.
final class WebEmitTests: XCTestCase {
    static let web = AuthAgent.Input(target: "web")
    static let backed = AuthAgent.Input(target: "web", backend: "supabase", env: ["url = AUTH_URL", "key = AUTH_ANON_KEY"])

    func testAWebCallWritesTheWholeFlowAndTheServerHalfOnlyWhenAsked() throws {
        let root = try WebFixture.site()
        let plain = try WebFixture.emitted(Self.web, root: root)
        XCTAssertEqual(Set(plain.keys), ["AuthFlow.tsx", "AuthSignIn.tsx", "AuthSignUp.tsx", "AuthCode.tsx", "AuthForgot.tsx", "AuthNewPassword.tsx",
                                         "AuthDone.tsx", "AuthField.tsx", "AuthButton.tsx", "AuthNote.tsx", "AuthMark.tsx", "useAuthSubmit.ts",
                                         "authTypes.ts", "authWords.ts", "authLaunch.ts", "auth.module.css"])
        let backed = try WebFixture.emitted(Self.backed, root: root)
        XCTAssertEqual(Set(backed.keys), Set(plain.keys).union(["authActions.ts"]))
        XCTAssertTrue(try XCTUnwrap(plain["AuthFlow.tsx"]).hasPrefix("'use client';"), "the root holds the step in the browser")
        XCTAssertTrue(try XCTUnwrap(backed["authActions.ts"]).hasPrefix("'use server';"), "the server half runs on the server only")
        for (name, text) in plain {
            XCTAssertFalse(text.contains("{{"), "\(name): every value filled")
            XCTAssertFalse(text.contains("//@"), "\(name): no marker reaches the site")
        }
    }

    func testEveryStepSaysItsWordsAndCallsOnlyItsOwnHandler() throws {
        let files = try WebFixture.emitted(Self.web, root: WebFixture.site())
        let flow = try XCTUnwrap(files["AuthFlow.tsx"])
        for step in ["signIn", "signUp", "code", "forgot", "newPassword", "done"] {
            XCTAssertTrue(flow.contains("step === '\(step)'"), "the flow shows the \(step) step")
        }
        // A handler left out hides its control: each screen is drawn only with its own handler.
        for (step, handler) in [("signUp", "signUp"), ("code", "verify"), ("forgot", "reset"), ("newPassword", "setPassword")] {
            XCTAssertTrue(flow.contains("step === '\(step)' && \(handler)"), "\(step) needs \(handler)")
        }
        XCTAssertTrue(flow.contains("onSignUp={signUp ? () => go('signUp') : undefined}"))
        XCTAssertTrue(flow.contains("onForgot={reset ? () => go('forgot') : undefined}"))
        let code = try XCTUnwrap(files["AuthCode.tsx"])
        XCTAssertTrue(code.contains("autoComplete=\"one-time-code\""))
        XCTAssertTrue(code.contains("if (digits.length === authTuning.codeLength) check(digits);"), "the last digit sends the code")
        let note = try XCTUnwrap(files["AuthNote.tsx"])
        XCTAssertTrue(note.contains("role=\"alert\"") && note.contains("role=\"status\""), "errors alert, notices are said politely")
        let field = try XCTUnwrap(files["AuthField.tsx"])
        XCTAssertFalse(field.contains("disabled={"), "a sending field is read-only, never disabled, so what was typed stays")
        XCTAssertTrue(field.contains("readOnly"))
    }

    func testWordsAreDataInTheirOwnFile() throws {
        var input = Self.web
        input.strings = [#"signIn.title = "Say \"hi\" </script> ${x}""#, #"done.title = "All set""#]
        let words = try XCTUnwrap(WebFixture.emitted(input, root: WebFixture.site())["authWords.ts"])
        XCTAssertTrue(words.contains(#""signIn.title": "Say \"hi\" </script> ${x}","#), words)
        XCTAssertTrue(words.contains(#""done.title": "All set","#))
        XCTAssertTrue(words.contains(#""newPassword.title": "Choose a new password","#), "a key left out says its default")
        XCTAssertTrue(words.contains("codeLength: 6,") && words.contains("passwordMinimum: 6,"))
    }

    func testTheServerHalfReadsTheNamesItWasGivenAndNoClientFileReadsAny() throws {
        let files = try WebFixture.emitted(Self.backed, root: WebFixture.site())
        let actions = try XCTUnwrap(files["authActions.ts"])
        XCTAssertTrue(actions.contains("process.env.AUTH_URL") && actions.contains("process.env.AUTH_ANON_KEY"))
        XCTAssertTrue(actions.contains("httpOnly: true"))
        for route in ["token?grant_type=password", "'signup'", "'verify'", "'resend'", "'recover'", "'user'"] {
            XCTAssertTrue(actions.contains(route), "the server half calls \(route)")
        }
        for (name, text) in files where name != "authActions.ts" {
            XCTAssertFalse(text.contains("process.env"), "\(name) reads no environment: a browser is handed it")
        }
        let defaults = try XCTUnwrap(WebFixture.emitted(AuthAgent.Input(target: "web", backend: "supabase"), root: WebFixture.site())["authActions.ts"])
        XCTAssertTrue(defaults.contains("process.env.SUPABASE_URL") && defaults.contains("process.env.SUPABASE_ANON_KEY"))
    }

    func testAMappedRoleWinsAndARoleLeftOutKeepsTheSitesOwn() throws {
        let plain = try XCTUnwrap(WebFixture.emitted(Self.web, root: WebFixture.site())["auth.module.css"])
        XCTAssertFalse(plain.contains("font-family"), "a face left out is not declared, so the site's heading and body rules reach the flow")
        XCTAssertTrue(plain.contains("color: rgb(var(--accent-text, var(--accent)));"), "the house accent where the site has one")
        XCTAssertTrue(plain.contains("color: rgb(var(--ink) / var(--ink-muted, 0.78));"), "muted words read the site's ink itself")
        XCTAssertFalse(plain.contains("currentColor 72%"), "never a share of a colour the site may already have softened")
        var input = Self.web
        input.look = ["accent = var(--brand)", "titleFace = \"Lora\", Georgia, serif"]
        let mapped = try XCTUnwrap(WebFixture.emitted(input, root: WebFixture.site())["auth.module.css"])
        XCTAssertTrue(mapped.hasPrefix(plain.trimmingCharacters(in: .newlines)), "the module's own rules first")
        XCTAssertTrue(mapped.hasSuffix(".title {\n  font-family: \"Lora\", Georgia, serif;\n}\n"), mapped)
        XCTAssertTrue(mapped.contains(".link, .footerLink {\n  color: var(--brand);\n}"))
        XCTAssertTrue(mapped.contains("border-bottom-color: var(--brand);\n  box-shadow: 0 1px 0 0 var(--brand);"))
    }

    func testEveryProblemWithAWebCallIsSaidAtOnce() throws {
        let root = try WebFixture.site()
        var input = Self.web
        input.look = ["accent = red; } body { color: red", "shadow = none"]
        input.tuning = ["mark.turn = 4", "code.length = 12"]
        input.env = ["url = https://example.supabase.co"]
        input.imports = ["DesignKit"]
        input.backend = "firebase"
        input.mark = "Image(\"Logo\").png"
        let reasons = WebFixture.refusals(input, root: root)
        for part in ["one CSS value", "`shadow` is not a web look role", "`mark.turn` is the SwiftUI flow's", "code.length",
                     "the name of an environment variable", "imports: the SwiftUI flow's", "backend `firebase`", "a picture's address"] {
            XCTAssertTrue(reasons.contains { $0.contains(part) }, "said: \(part)\n\(reasons.joined(separator: "\n"))")
        }
        XCTAssertTrue(WebFixture.refusals(AuthAgent.Input(target: "web", env: ["key = MY_KEY"]), root: root)
            .contains { $0.contains("add `\"backend\": \"supabase\"`") }, "env names what a server half reads")
    }

    func testTheSwiftUIFlowRefusesTheWebsFieldsAndAnUnknownTargetIsRefused() throws {
        let reasons = Fixture.refusals(AuthAgent.Input(backend: "supabase", env: ["url = AUTH_URL"]))
        XCTAssertEqual(reasons.count, 2, reasons.joined(separator: "\n"))
        XCTAssertTrue(reasons.allSatisfy { $0.contains("\"target\": \"web\"") })
        XCTAssertThrowsError(try AuthTarget.read("react")) { error in
            XCTAssertTrue("\(error)".contains("`web` a Next site's React components"), "\(error)")
        }
        XCTAssertEqual(try AuthTarget.read(nil), .swiftui)
        XCTAssertEqual(try AuthTarget.read(" Web "), .web)
    }

    func testThePrefixRenamesTheComponentsAndTheirFilesOnly() throws {
        var input = Self.backed
        input.prefix = "Kit"
        let files = try WebFixture.emitted(input, root: WebFixture.site())
        XCTAssertNotNil(files["KitAuthFlow.tsx"])
        XCTAssertNotNil(files["authWords.ts"], "the support files keep their names in the flow's own folder")
        let flow = try XCTUnwrap(files["KitAuthFlow.tsx"])
        XCTAssertTrue(flow.contains("export function KitAuthFlow("))
        XCTAssertTrue(flow.contains("import { KitAuthSignIn } from './KitAuthSignIn';"))
        XCTAssertTrue(flow.contains("AuthFlowProps"), "a name that only starts with a component's stays")
    }

    func testTheMarkIsAPictureWordsOrNothing() throws {
        let root = try WebFixture.site()
        var input = Self.web
        XCTAssertEqual(try XCTUnwrap(WebFixture.emitted(input, root: root)["AuthMark.tsx"]).contains("return null;"), true)
        input.mark = "/mark.svg"
        XCTAssertTrue(try XCTUnwrap(WebFixture.emitted(input, root: root)["AuthMark.tsx"]).contains(#"src={ "/mark.svg" }"#))
        input.mark = "Tidepool"
        XCTAssertTrue(try XCTUnwrap(WebFixture.emitted(input, root: root)["AuthMark.tsx"]).contains(#"{ "Tidepool" }"#))
    }

    func testThePageImportsTheFlowFromWhereThePageGoes() throws {
        let root = try WebFixture.site()
        let call = try WebCall.read(Self.backed, root: root)
        let files = AgentFiles(directory: root.path)
        let body = AuthAgent.webBody(call, root: "AuthFlow", page: root.appendingPathComponent(AuthAgent.pageFolder(root)),
                                     folder: files.resolve(call.into))
        XCTAssertTrue(body.contains("import { AuthFlow } from '../../components/auth/AuthFlow';"), body)
        XCTAssertTrue(body.contains("from '../../components/auth/authActions';"))
        XCTAssertTrue(body.contains("const who = await currentUser();"))
        let source = try WebFixture.site(source: true)
        XCTAssertEqual(WebCall.defaultInto(root: source), "src/components/auth")
        XCTAssertEqual(AuthAgent.pageFolder(source), "src/app/sign-in")
        XCTAssertEqual(AuthAgent.relativePath(from: URL(fileURLWithPath: "/s/app/sign-in"), to: URL(fileURLWithPath: "/s/lib/auth")), "../../lib/auth")
        XCTAssertEqual(AuthAgent.relativePath(from: URL(fileURLWithPath: "/s/app"), to: URL(fileURLWithPath: "/s/app/auth")), "./auth")
        // Under /private/tmp, with the flow's folder there and the page's not yet: both keep the head the host gave.
        let tmp = URL(fileURLWithPath: "/private/tmp/auth-\(UUID().uuidString.prefix(8))", isDirectory: true)
        try FileManager.default.createDirectory(at: tmp.appendingPathComponent("components/auth"), withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tmp) }
        XCTAssertEqual(AuthAgent.relativePath(from: tmp.appendingPathComponent("app/sign-in"), to: tmp.appendingPathComponent("components/auth")),
                       "../../components/auth")
    }

    func testALandingThatFailsHalfWayPutsEveryFileBack() throws {
        let root = try Fixture.folder()
        let stage = try Fixture.folder()
        let kept = root.appendingPathComponent("a.txt")
        try Data("before".utf8).write(to: kept)
        // The second file's folder is a file, so its move fails after the first has landed.
        try Data("in the way".utf8).write(to: root.appendingPathComponent("blocked"))
        let first = stage.appendingPathComponent("0-a.txt"), second = stage.appendingPathComponent("1-b.txt")
        try Data("after".utf8).write(to: first)
        try Data("new".utf8).write(to: second)
        XCTAssertThrowsError(try AgentFiles(directory: root.path).land([(first, kept), (second, root.appendingPathComponent("blocked/b.txt"))], in: stage)) { error in
            XCTAssertTrue("\(error)".contains("every file the call had moved was put back"), "\(error)")
        }
        XCTAssertEqual(try String(contentsOf: kept, encoding: .utf8), "before", "the file the call replaced is back as it was")
    }

    // MARK: - With TypeScript (`WEB_MODULES`)

    func testEveryCombinationParsesWithTheProjectsTypeScript() throws {
        let root = try WebFixture.site()
        try WebFixture.linkModules(root)
        let folder = try Fixture.folder()
        var calls: [AuthAgent.Input] = []
        for mark in [nil, "/mark.svg", "Tidepool"] {
            for invalid in [nil, "signIn.invalid = \"Check the email and password.\""] {
                for backend in [nil, "supabase"] {
                    calls.append(AuthAgent.Input(mark: mark, strings: invalid.map { [$0] }, prefix: mark == nil ? "Kit" : nil,
                                                 target: "web", backend: backend))
                }
            }
        }
        for (number, input) in calls.enumerated() {
            let files = try WebFixture.emitted(input, root: root).filter { $0.key.hasSuffix(".ts") || $0.key.hasSuffix(".tsx") }
            var urls: [URL] = []
            for (name, text) in files {
                let url = folder.appendingPathComponent("\(number)-\(name)")
                try Data(text.utf8).write(to: url)
                urls.append(url)
            }
            XCTAssertNil(try TSXCheck.check(urls, project: root), "call \(number) parses")
        }
    }

    func testTSXThatDoesNotParseStopsTheCallAndNothingLands() throws {
        let root = try WebFixture.site()
        try WebFixture.linkModules(root)
        let files = AgentFiles(directory: root.path)
        let good = root.appendingPathComponent("components/auth/Good.tsx")
        let bad = root.appendingPathComponent("components/auth/Bad.tsx")
        XCTAssertThrowsError(try files.write([(good, "export const A = () => <p>a</p>;\n"), (bad, "export const B = () => <p>b;\n")])) { error in
            guard case AgentFilesError.unparsedScript(let lines) = error else { return XCTFail("\(error)") }
            XCTAssertTrue(lines.contains("components/auth/Bad.tsx:"), "named as the project knows it: \(lines)")
        }
        XCTAssertFalse(FileManager.default.fileExists(atPath: good.path), "nothing landed")
    }

    func testAWebCallLandsTheFlowInTheSiteAndAnswersThePage() async throws {
        let root = try WebFixture.site()
        try WebFixture.linkModules(root)
        var call = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(Self.backed)) as? [String: Any])
        call["directory"] = root.path
        let data = try await AnyAgentPackage(AuthAgent.self).perform(JSONSerialization.data(withJSONObject: call),
                                                                      host: AgentHost(directory: root.path, ask: "add sign-in", phase: .craft))
        let answer = try JSONDecoder().decode(AuthResult.self, from: data)
        XCTAssertEqual(answer.paths.count, 17)
        XCTAssertTrue(answer.paths.allSatisfy { $0.hasPrefix(root.appendingPathComponent("components/auth").path) })
        XCTAssertTrue(answer.body.contains("export default async function SignInPage()"))
        XCTAssertTrue(answer.notes.contains { $0.contains("AUTH_URL and AUTH_ANON_KEY") })
        XCTAssertEqual(Set(answer.made.map(\.kind)), ["component", "support", "action"])
        let again = try await AnyAgentPackage(AuthAgent.self).perform(JSONSerialization.data(withJSONObject: call),
                                                                       host: AgentHost(directory: root.path, ask: "add sign-in", phase: .craft))
        XCTAssertTrue(try JSONDecoder().decode(AuthResult.self, from: again).made.allSatisfy { $0.state == .unchanged },
                      "the same call writes the same files")
    }
}
