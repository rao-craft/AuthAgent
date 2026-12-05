//  WHAT: A web call read whole: the mark, the look roles it maps to CSS, every word (the call's, else the default),
//        the code's length and a password's minimum, its launch names, the server half and the names it reads, the
//        prefix and the folder; and from them the flags and values the templates are filled with.
//  PIN:  EVERY PROBLEM AT ONCE, as for SwiftUI: each line is read even after one fails, a field that is SwiftUI's
//        alone is named with what the web takes instead, and nothing is planned until there are none.

import Foundation

struct WebCall: Sendable {
    let mark: WebMark
    /// Role name → the CSS value the call maps it to; a role left out keeps the site's own.
    let look: [String: String]
    /// Key → the words, the call's or the default, for every key.
    let words: [String: String]
    let codeLength: Int
    let passwordMinimum: Int
    let launch: [LaunchState]
    let prefix: String
    let into: String
    /// Whether the server half is written: `backend = supabase`.
    let backend: Bool
    let env: WebEnv
    let setWords: Set<String>

    /// The tuning keys a web flow reads; every other is SwiftUI's.
    static let tuningKeys: Set<String> = ["code.length", "password.minimum"]

    /// The folder the flow goes in when the call names none: beside the site's other components, under `src/` when
    /// the site keeps its app there.
    static func defaultInto(root: URL) -> String {
        let manager = FileManager.default
        let source = manager.fileExists(atPath: root.appendingPathComponent("src/app").path)
            && !manager.fileExists(atPath: root.appendingPathComponent("app").path)
        return source ? "src/components/auth" : "components/auth"
    }

    static func read(_ input: AuthAgent.Input, root: URL) throws(AuthError) -> WebCall {
        var problems: [String] = []

        var mark = WebMark.none
        do { mark = try WebMark.read(input.mark) } catch { problems.append("\(error)") }

        var look: [String: String] = [:]
        for line in input.look ?? [] where !line.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            do {
                let assignment = try WebLookLine.parse(line)
                if look[assignment.role.name] != nil {
                    problems.append("look `\(line)`: `\(assignment.role.name)` is mapped twice; keep one line a role")
                } else {
                    look[assignment.role.name] = assignment.value
                }
            } catch { problems.append("\(error)") }
        }

        var words = Dictionary(uniqueKeysWithValues: WebStringKeys.all.map { ($0.key, $0.english) })
        var setWords: Set<String> = []
        for line in input.strings ?? [] where !line.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            do {
                let assignment = try StringLine.parse(line, keys: WebStringKeys.all)
                if !setWords.insert(assignment.key.key).inserted {
                    problems.append("strings `\(line)`: `\(assignment.key.key)` is set twice; keep one line a key")
                } else {
                    words[assignment.key.key] = assignment.words
                }
            } catch { problems.append("\(error)") }
        }

        var codeLength = 6, passwordMinimum = 6
        var setTuning: Set<String> = []
        for line in input.tuning ?? [] where !line.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            do {
                let assignment = try TuningLine.parse(line)
                guard tuningKeys.contains(assignment.key.key) else {
                    problems.append("tuning `\(line)`: `\(assignment.key.key)` is the SwiftUI flow's; a web flow reads code.length and password.minimum")
                    continue
                }
                guard setTuning.insert(assignment.key.key).inserted else {
                    problems.append("tuning `\(line)`: `\(assignment.key.key)` is set twice; keep one line a key")
                    continue
                }
                if let number = Int(assignment.value.swift) {
                    if assignment.key.key == "code.length" { codeLength = number } else { passwordMinimum = number }
                }
            } catch { problems.append("\(error)") }
        }

        var launch: [LaunchState] = []
        for line in input.launch ?? [] where !line.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            do {
                let state = try LaunchLine.parse(line)
                if launch.contains(where: { $0.destination == state.destination }) {
                    problems.append("launch `\(line)`: `\(state.destination)` is named twice; one line a name")
                } else {
                    launch.append(state)
                }
            } catch { problems.append("\(error)") }
        }

        let backendWord = (input.backend ?? "").trimmingCharacters(in: .whitespaces).lowercased()
        if !backendWord.isEmpty, backendWord != "supabase" {
            problems.append("backend `\(input.backend ?? "")`: the server half is written for supabase; leave backend out and hand the flow the site's own handlers")
        }
        let backend = backendWord == "supabase"
        var env = WebEnv()
        var setEnv: Set<String> = []
        for line in input.env ?? [] where !line.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            do {
                let named = try WebEnvLine.parse(line)
                if !setEnv.insert(named.key).inserted {
                    problems.append("env `\(line)`: `\(named.key)` is named twice; one line a key")
                } else if named.key == "url" {
                    env.url = named.name
                } else {
                    env.key = named.name
                }
            } catch { problems.append("\(error)") }
        }
        if !setEnv.isEmpty, !backend {
            problems.append("env: names what the server half reads, and this call writes none; add `\"backend\": \"supabase\"`")
        }
        if env.url == env.key {
            problems.append("env: url and key both name `\(env.url)`; each reads a variable of its own")
        }
        if !(input.imports ?? []).filter({ !$0.trimmingCharacters(in: .whitespaces).isEmpty }).isEmpty {
            problems.append("imports: the SwiftUI flow's; a web flow imports what it uses itself")
        }

        let prefix = (input.prefix ?? "").trimmingCharacters(in: .whitespaces)
        if !prefix.isEmpty, !SwiftName.isTypeName(prefix) {
            problems.append("prefix `\(prefix)`: not a prefix for component names; UpperCamelCase letters and digits, like `Kit`")
        }
        let into = (input.into ?? "").trimmingCharacters(in: .whitespaces)
        guard problems.isEmpty else { throw .problems(problems) }
        return WebCall(mark: mark, look: look, words: words, codeLength: codeLength, passwordMinimum: passwordMinimum,
                       launch: launch, prefix: prefix, into: into.isEmpty ? defaultInto(root: root) : into, backend: backend,
                       env: env, setWords: setWords)
    }

    // MARK: - What the templates read

    var flags: Set<String> {
        var flags: Set<String> = []
        switch mark {
        case .image: flags.insert("mark.image")
        case .words: flags.insert("mark.words")
        case .none: break
        }
        if words["signIn.invalid"]?.isEmpty == false { flags.insert("signIn.check") }
        return flags
    }

    var values: [String: String] {
        var values = ["w:env.url": env.url, "w:env.key": env.key]
        switch mark {
        case .image(let address): values["w:mark"] = WebWordsEmitter.json(address)
        case .words(let words): values["w:mark"] = WebWordsEmitter.json(words)
        case .none: break
        }
        return values
    }
}
