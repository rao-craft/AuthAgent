//  WHAT: A web look line read: the role it maps and the CSS value, as the call wrote it.
//
//            accent = var(--brand)
//            paper = #fbf8f0
//            titleFace = "Playfair Display", Georgia, serif
//
//  PIN:  A VALUE STAYS A VALUE. Nothing that ends a declaration or a rule (`;`, a brace, a line break, a comment) is
//        taken, so a line can never write CSS of its own beside the value.

import Foundation

struct WebLookAssignment: Sendable, Equatable {
    let role: WebLookRole
    let value: String
}

enum WebLookLine {
    static func parse(_ line: String) throws(LineRefusal) -> WebLookAssignment {
        let text = line.trimmingCharacters(in: .whitespacesAndNewlines)
        let roles = WebLookRoles.all.map(\.name).joined(separator: ", ")
        guard let parsed = KeyLine.split(text) else {
            throw LineRefusal(field: "look", line: line, reason: "a web look line is `role = CSS value`, like `accent = var(--brand)`")
        }
        guard let role = WebLookRoles.named(parsed.key) else {
            throw LineRefusal(field: "look", line: line, reason: "`\(parsed.key)` is not a web look role; the roles are \(roles)")
        }
        let value = parsed.value
        guard !value.isEmpty else {
            throw LineRefusal(field: "look", line: line, reason: "no value: `\(role.name) = var(--brand)`, or leave the line out to keep the site's own")
        }
        guard value.count <= 200, value.rangeOfCharacter(from: CharacterSet(charactersIn: ";{}<>\n\r\\")) == nil,
              !value.contains("/*"), !value.contains("*/") else {
            throw LineRefusal(field: "look", line: line, reason: "a look value is one CSS value, with no `;`, braces, angle brackets, backslashes, comments or line breaks")
        }
        return WebLookAssignment(role: role, value: value)
    }
}
