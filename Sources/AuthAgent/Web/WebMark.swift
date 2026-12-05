//  WHAT: The site's mark at the head of Sign In and Sign Up on the web: a picture the site serves (`/mark.svg`), the
//        site's name in words, or nothing (left out: the site's own header already says whose it is).

import Foundation

enum WebMark: Sendable, Equatable {
    case none
    case image(String)
    case words(String)

    static func read(_ value: String?) throws(LineRefusal) -> WebMark {
        let text = (value ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if text.isEmpty { return .none }
        guard text.count <= 120, !text.contains(where: \.isNewline) else {
            throw LineRefusal(field: "mark", line: text, reason: "a mark is a picture's address (`/mark.svg`) or a few words, on one line")
        }
        let lower = text.lowercased()
        let picture = [".svg", ".png", ".jpg", ".jpeg", ".webp", ".avif", ".gif"].contains { lower.hasSuffix($0) }
        if picture {
            guard text.hasPrefix("/") || lower.hasPrefix("https://") || lower.hasPrefix("http://") else {
                throw LineRefusal(field: "mark", line: text, reason: "a picture's address from the site's root, like `/mark.svg` for public/mark.svg")
            }
            return .image(text)
        }
        return .words(text)
    }
}
