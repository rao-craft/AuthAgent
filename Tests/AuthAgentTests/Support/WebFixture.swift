import Foundation
import XCTest
@testable import AuthAgent

/// A Next site for the web flow's tests. What needs TypeScript (a landing, a parse) or Next (a build) reads the
/// `node_modules` named by `WEB_MODULES` (next, react, react-dom, typescript and their types); without it, those
/// tests are skipped and say so.
enum WebFixture {
    static var modules: URL? {
        ProcessInfo.processInfo.environment["WEB_MODULES"].map { URL(fileURLWithPath: $0, isDirectory: true) }
    }

    /// A site's folder: `app/` (or `src/app/` with `source`), a package.json and nothing installed.
    static func site(source: Bool = false) throws -> URL {
        let root = try Fixture.folder().appendingPathComponent("tidepool", isDirectory: true)
        let app = root.appendingPathComponent(source ? "src/app" : "app", isDirectory: true)
        try FileManager.default.createDirectory(at: app, withIntermediateDirectories: true)
        try Data(package.utf8).write(to: root.appendingPathComponent("package.json"))
        return root
    }

    /// `modules` as the site's `node_modules`: a link, enough for TypeScript to be found; or skips.
    static func linkModules(_ root: URL) throws {
        guard let modules else { throw XCTSkip("WEB_MODULES names a node_modules with typescript in it") }
        try FileManager.default.createSymbolicLink(at: root.appendingPathComponent("node_modules"), withDestinationURL: modules)
    }

    /// Every file a web call writes, by file name, made without the disk.
    static func emitted(_ input: AuthAgent.Input, root: URL) throws -> [String: String] {
        let files = try WebPlan.files(for: WebCall.read(input, root: root))
        return Dictionary(uniqueKeysWithValues: files.map { ($0.file, $0.text) })
    }

    /// The reasons a web call is refused with, or none when it is read.
    static func refusals(_ input: AuthAgent.Input, root: URL) -> [String] {
        do {
            _ = try WebCall.read(input, root: root)
            return []
        } catch {
            if case .problems(let reasons) = error { return reasons }
            return []
        }
    }

    static let package = """
        {
          "name": "tidepool",
          "private": true,
          "scripts": { "build": "next build", "start": "next start" },
          "dependencies": { "next": "16.3.6", "react": "19.2.8", "react-dom": "19.2.8" },
          "devDependencies": { "typescript": "5.9.3", "@types/react": "19.2.7", "@types/react-dom": "19.2.3", "@types/node": "24.10.1" }
        }

        """
}
