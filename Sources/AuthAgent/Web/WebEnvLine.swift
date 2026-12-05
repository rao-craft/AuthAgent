//  WHAT: Where the server half finds the sign-in service: the names of the two environment variables it reads, never
//        their values.
//
//            url = AUTH_URL
//            key = AUTH_ANON_KEY
//
//        Left out, they are SUPABASE_URL and SUPABASE_ANON_KEY.
//  PIN:  A NAME, NEVER A VALUE. A line whose right side is not an environment variable's name is refused, so an
//        address or a key never reaches a file the agent writes.

import Foundation

struct WebEnv: Sendable, Equatable {
    var url = "SUPABASE_URL"
    var key = "SUPABASE_ANON_KEY"
}

enum WebEnvLine {
    static func parse(_ line: String) throws(LineRefusal) -> (key: String, name: String) {
        let text = line.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let parsed = KeyLine.split(text) else {
            throw LineRefusal(field: "env", line: line, reason: "an env line is `url = NAME` or `key = NAME`, naming the variable the server reads")
        }
        let key = parsed.key.lowercased()
        guard key == "url" || key == "key" else {
            throw LineRefusal(field: "env", line: line, reason: "`\(parsed.key)` is not an env key; the keys are url (the service's address) and key (the key each call sends)")
        }
        guard parsed.value.range(of: #"^[A-Z_][A-Z0-9_]*$"#, options: .regularExpression) != nil else {
            throw LineRefusal(field: "env", line: line, reason: "the name of an environment variable, in capitals, like `AUTH_URL`; never its value")
        }
        return (key, parsed.value)
    }
}
