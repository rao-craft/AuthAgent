import Foundation
import GraniteAgents
import XCTest
@testable import AuthAgent

/// The web flow built as a site builds it, only with `WEB_BUILD=1` and `WEB_MODULES` (under a minute, offline): a
/// small Next site, the agent's flow and server half written into it through the roster, the answer's page written
/// where its notes say, the packages laid in by clone; `next build` passes (it type-checks every file), `next start`
/// serves /sign-in with the flow's words on it, and no file the browser is handed holds the service's key.
final class WebBuildTests: XCTestCase {
    func testTheFlowBuildsAndServesInANextSite() async throws {
        guard ProcessInfo.processInfo.environment["WEB_BUILD"] == "1" else { throw XCTSkip("WEB_BUILD=1 builds a site with the flow in it") }
        guard let modules = WebFixture.modules else { throw XCTSkip("WEB_MODULES names a node_modules with next, react and typescript") }
        let root = try WebFixture.site()
        try Self.write(root, "tsconfig.json", Self.tsconfig)
        try Self.write(root, "next-env.d.ts", "/// <reference types=\"next\" />\n/// <reference types=\"next/image-types/global\" />\n")
        try Self.write(root, "app/layout.tsx", Self.layout)
        try Self.write(root, "app/globals.css", ":root {\n  --accent: 47 93 80;\n  --leaf: 253 251 244;\n}\n\nbody {\n  margin: 0;\n  font-family: Georgia, serif;\n}\n")
        try Self.write(root, "app/page.tsx", "import Link from 'next/link';\n\nexport default function Home() {\n  return (\n    <main>\n      <h1>Tidepool</h1>\n      <Link href=\"/sign-in\">Sign in</Link>\n    </main>\n  );\n}\n")
        let clone = Process()
        clone.executableURL = URL(fileURLWithPath: "/bin/cp")
        clone.arguments = ["-c", "-R", modules.path, root.appendingPathComponent("node_modules").path]
        try clone.run()
        clone.waitUntilExit()
        XCTAssertEqual(clone.terminationStatus, 0, "the packages laid in")

        let call: [String: Any] = ["target": "web", "backend": "supabase", "env": ["url = AUTH_URL", "key = AUTH_ANON_KEY"],
                                   "strings": ["signIn.title = \"Welcome back to Tidepool\""], "launch": ["join = signUp"],
                                   "directory": root.path]
        let data = try await AnyAgentPackage(AuthAgent.self).perform(JSONSerialization.data(withJSONObject: call),
                                                                      host: AgentHost(directory: root.path, ask: "add sign-in", phase: .craft))
        let answer = try JSONDecoder().decode(AuthResult.self, from: data)
        try Self.write(root, "app/sign-in/page.tsx", answer.body)

        let build = try Self.run(["node", "node_modules/next/dist/bin/next", "build"], in: root, limit: 300)
        XCTAssertEqual(build.status, 0, "next build passes:\n\(build.output.suffix(3000))")
        guard build.status == 0 else { return }

        let port = Int.random(in: 41000...48000)
        let server = Process()
        server.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        server.arguments = ["node", "node_modules/next/dist/bin/next", "start", "-p", String(port), "-H", "127.0.0.1"]
        server.currentDirectoryURL = root
        server.environment = ProcessInfo.processInfo.environment.merging(["AUTH_URL": "http://127.0.0.1:9", "AUTH_ANON_KEY": "stand-in"]) { $1 }
        server.standardOutput = FileHandle.nullDevice
        server.standardError = FileHandle.nullDevice
        try server.run()
        defer { server.terminate() }
        var page = ""
        for _ in 0..<60 {
            if let (body, reply) = try? await URLSession.shared.data(from: URL(string: "http://127.0.0.1:\(port)/sign-in")!),
               (reply as? HTTPURLResponse)?.statusCode == 200 {
                page = String(decoding: body, as: UTF8.self)
                break
            }
            try await Task.sleep(for: .milliseconds(500))
        }
        XCTAssertTrue(page.contains("Welcome back to Tidepool"), "/sign-in serves the flow with the call's words")
        XCTAssertTrue(page.contains("Forgot password?") && page.contains("Create one"), "a handler handed in draws its control")

        // Nothing the browser is handed names the key's variable or its value.
        let staticFolder = root.appendingPathComponent(".next/static")
        for url in Self.files(under: staticFolder) where url.pathExtension == "js" {
            let text = try String(contentsOf: url, encoding: .utf8)
            XCTAssertFalse(text.contains("AUTH_ANON_KEY") || text.contains("stand-in"), "\(url.lastPathComponent) holds no key")
        }
    }

    /// Every file under `folder`, read outside any async context.
    static func files(under folder: URL) -> [URL] {
        guard let enumerator = FileManager.default.enumerator(at: folder, includingPropertiesForKeys: nil) else { return [] }
        return enumerator.allObjects.compactMap { $0 as? URL }
    }

    static func write(_ root: URL, _ path: String, _ text: String) throws {
        let url = root.appendingPathComponent(path)
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data(text.utf8).write(to: url)
    }

    static func run(_ arguments: [String], in folder: URL, limit: TimeInterval) throws -> (status: Int32, output: String) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        process.arguments = arguments
        process.currentDirectoryURL = folder
        process.environment = ProcessInfo.processInfo.environment.merging(["NEXT_TELEMETRY_DISABLED": "1"]) { $1 }
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe
        try process.run()
        let box = DataBox()
        let read = DispatchSemaphore(value: 0)
        DispatchQueue.global().async {
            box.data = pipe.fileHandleForReading.readDataToEndOfFile()
            read.signal()
        }
        let deadline = Date().addingTimeInterval(limit)
        while process.isRunning, Date() < deadline { Thread.sleep(forTimeInterval: 0.2) }
        if process.isRunning { process.terminate() }
        process.waitUntilExit()
        read.wait()
        return (process.terminationStatus, String(decoding: box.data, as: UTF8.self))
    }

    final class DataBox: @unchecked Sendable { var data = Data() }

    static let layout = """
        import './globals.css';

        export const metadata = { title: 'Tidepool' };

        export default function RootLayout({ children }: { children: React.ReactNode }) {
          return (
            <html lang="en">
              <body>{children}</body>
            </html>
          );
        }

        """

    static let tsconfig = """
        {
          "compilerOptions": {
            "target": "ES2022",
            "lib": ["dom", "dom.iterable", "esnext"],
            "allowJs": false,
            "skipLibCheck": true,
            "strict": true,
            "noEmit": true,
            "esModuleInterop": true,
            "module": "esnext",
            "moduleResolution": "bundler",
            "resolveJsonModule": true,
            "isolatedModules": true,
            "jsx": "react-jsx",
            "incremental": true,
            "plugins": [{ "name": "next" }]
          },
          "include": ["next-env.d.ts", "**/*.ts", "**/*.tsx", ".next/types/**/*.ts"],
          "exclude": ["node_modules"]
        }

        """
}
