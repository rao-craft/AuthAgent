//  WHAT: What a call writes the flow for: SwiftUI (the default, every call made before the web existed) or a Next
//        site's React. Read before any other field, because the look, the mark and the tuning grammars differ.

import Foundation

enum AuthTarget: String, Sendable, Equatable {
    case swiftui
    case web

    /// The call's `target`, read in any case; left out is SwiftUI.
    static func read(_ value: String?) throws(AuthError) -> AuthTarget {
        let word = (value ?? "").trimmingCharacters(in: .whitespaces).lowercased()
        if word.isEmpty { return .swiftui }
        guard let target = AuthTarget(rawValue: word) else {
            throw .problems(["target `\(value ?? "")`: not a target; `swiftui` (left out) writes SwiftUI views, `web` a Next site's React components"])
        }
        return target
    }
}
