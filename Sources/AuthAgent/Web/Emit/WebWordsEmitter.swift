//  WHAT: `authWords.ts`: every word the web flow shows, the call's where it set one and plain English otherwise, and
//        the two numbers the screens check against. The server half reads its messages from the same file, so one
//        file holds every word a reader sees.
//  PIN:  A WORD IS DATA. Each is written as a JSON string, so no word can end its literal or write code of its own.

import Foundation

enum WebWordsEmitter {
    static func emit(_ call: WebCall) -> String {
        var lines = [
            "// The sign-in flow's words, by key: the site's own where its call set them, plain English otherwise.",
            "export const authWords = {",
        ]
        for key in WebStringKeys.all {
            lines.append("  \(json(key.key)): \(json(call.words[key.key] ?? key.english)),")
        }
        lines += [
            "} as const;",
            "",
            "/** How many digits an emailed code has, and the fewest characters a new password takes. */",
            "export const authTuning = {",
            "  codeLength: \(call.codeLength),",
            "  passwordMinimum: \(call.passwordMinimum),",
            "} as const;",
        ]
        return lines.joined(separator: "\n") + "\n"
    }

    /// `text` as a JSON string, slashes left as they are.
    static func json(_ text: String) -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.withoutEscapingSlashes]
        guard let data = try? encoder.encode(text), let quoted = String(data: data, encoding: .utf8) else { return "\"\"" }
        return quoted
    }
}
