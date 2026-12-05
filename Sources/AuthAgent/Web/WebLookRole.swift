//  WHAT: The look roles a web flow reads: its colours and faces, each set by a `look` line to a CSS value
//        (`accent = var(--brand)`, `titleFace = var(--font-display)`). A role no line maps keeps what the site already
//        says: the page's own colour and type around the flow, and the house tokens (`--accent`, `--leaf`) where the
//        site has them. The one source of the web's look lines, of the rules a mapped role adds, and of the guide's
//        list.
//  PIN:  A ROLE LEFT OUT NEVER OVERRIDES THE SITE. A face no line maps is not declared at all, so the site's own
//        heading and body rules reach the flow; a colour left out reads a token with no fallback of its own, so a
//        site without the token keeps the colour the page around it has.

import Foundation

struct WebLookRole: Sendable, Equatable {
    /// The word on a look line: `accent`.
    let name: String
    /// One sentence: what it paints.
    let doc: String
    /// What a mapped value sets: one rule a selector, `{}` standing for the value.
    let rules: [(selector: String, declarations: String)]

    static func == (a: WebLookRole, b: WebLookRole) -> Bool { a.name == b.name }

    init(_ name: String, _ doc: String, _ rules: [(selector: String, declarations: String)]) {
        self.name = name; self.doc = doc; self.rules = rules
    }

    /// The CSS a mapped value adds, after the flow's own rules, so it wins over them.
    func css(_ value: String) -> String {
        rules.map { rule in
            "\(rule.selector) {\n" + rule.declarations.replacingOccurrences(of: "{}", with: value)
                .split(separator: ";").map { "  \($0.trimmingCharacters(in: .whitespaces));" }.joined(separator: "\n") + "\n}"
        }.joined(separator: "\n\n")
    }
}

enum WebLookRoles {
    static let all: [WebLookRole] = [
        .init("paper", "Behind the flow's card; the site's --leaf where it has one, else the page itself.",
              [(".flow", "background: {}")]),
        .init("ink", "The flow's text: titles, fields and buttons; the page's own colour when left out.",
              [(".flow", "color: {}")]),
        .init("muted", "Subtitles, field labels, the code's caption and the footer's question; the site's --ink at its --ink-muted (0.78) where it has one, else the page's own colour.",
              [(".subtitle, .label, .hint, .footer", "color: {}")]),
        .init("accent", "The links (\"Forgot password?\", the footer's link) and a field's line while it is focused; the site's --accent-text or --accent where it has one.",
              [(".link, .footerLink", "color: {}"), (".input:focus-visible", "border-bottom-color: {}; box-shadow: 0 1px 0 0 {}")]),
        .init("danger", "What went wrong, and the line under a field that is wrong; a red mixed with the ink when left out.",
              [(".error", "color: {}"), (".input.inputWrong", "border-bottom-color: {}")]),
        .init("line", "The line under a field and the card's edge; the ink at 30% and 14% when left out.",
              [(".input", "border-bottom-color: {}"), (".flow", "border-color: {}")]),
        .init("control", "The button's label and outline; the ink when left out.",
              [(".button", "color: {}; border-color: {}")]),
        .init("titleFace", "The titles' face; the site's own heading face when left out.",
              [(".title", "font-family: {}")]),
        .init("bodyFace", "Everything else's face; the page's own when left out.",
              [(".flow", "font-family: {}")]),
    ]

    static func named(_ word: String) -> WebLookRole? {
        let lower = word.lowercased()
        return all.first { $0.name.lowercased() == lower }
    }
}
