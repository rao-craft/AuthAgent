//  WHAT: TypeScript and TSX checked for syntax by TypeScript's own parser, as the project has it: the `typescript`
//        package in the project's `node_modules` (or a folder above it), else the one `tsc` on the PATH belongs to,
//        run by Node. Each file is read as the compiler reads it when it transpiles it alone, so a file is judged by
//        what it says, not by whether the project's packages are installed yet.
//  PIN:  A FILE THAT DOES NOT PARSE STOPS THE CALL. The compiler's own lines come back, each naming its file as the
//        project will know it; nothing is written.
//  PIN:  NEVER PRINT. Stdout is the wire's; the check's output is read from its own pipe.

import Foundation

enum TSXCheck {
    /// What stands in the way of a check: no Node, or no TypeScript to parse with.
    struct Missing: Error, Equatable, CustomStringConvertible {
        let description: String
    }

    /// `files` parsed; nil when every one parses, else the compiler's lines. Throws `Missing` when nothing here can
    /// parse them.
    static func check(_ files: [URL], project root: URL, environment: [String: String] = ProcessInfo.processInfo.environment) throws -> String? {
        guard !files.isEmpty else { return nil }
        guard let node = find("node", environment: environment) else {
            throw Missing(description: "Node is not on this Mac's PATH, so the TSX written could not be checked: install it from nodejs.org, then call again")
        }
        guard let typescript = typescript(near: root, environment: environment) else {
            throw Missing(description: "TypeScript is in neither the project's node_modules nor on the PATH, so the TSX written could not be checked: run `npm install --save-dev typescript` in the project (or `npm install` when package.json names it), then call again")
        }
        let script = FileManager.default.temporaryDirectory.appendingPathComponent("tsx-check-\(UUID().uuidString.prefix(8)).cjs")
        try Data(source.utf8).write(to: script)
        defer { try? FileManager.default.removeItem(at: script) }

        let process = Process()
        process.executableURL = node
        process.arguments = [script.path, typescript.path] + files.map(\.path)
        process.environment = environment
        let out = Pipe(), err = Pipe()
        process.standardOutput = out
        process.standardError = err
        try process.run()
        let data = out.fileHandleForReading.readDataToEndOfFile()
        let errors = err.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        let text = String(decoding: data, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
        if process.terminationStatus == 0 { return nil }
        if text.isEmpty {
            throw Missing(description: "TypeScript could not be run to check the TSX written: " + String(decoding: errors, as: UTF8.self).split(separator: "\n").suffix(2).joined(separator: " "))
        }
        return text
    }

    /// The `typescript` package's entry: in `node_modules` at the project or a folder above it, else beside the `tsc`
    /// on the PATH.
    static func typescript(near root: URL, environment: [String: String]) -> URL? {
        var folder = root
        for _ in 0..<6 {
            let entry = folder.appendingPathComponent("node_modules/typescript/lib/typescript.js")
            if FileManager.default.fileExists(atPath: entry.path) { return entry }
            let parent = folder.deletingLastPathComponent()
            if parent.path == folder.path { break }
            folder = parent
        }
        guard let tsc = find("tsc", environment: environment) else { return nil }
        // `tsc` is a link to the package's bin/tsc; its lib sits beside bin.
        let real = tsc.resolvingSymlinksInPath()
        let entry = real.deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("lib/typescript.js")
        return FileManager.default.fileExists(atPath: entry.path) ? entry : nil
    }

    static func find(_ name: String, environment: [String: String]) -> URL? {
        let path = environment["PATH"] ?? "/usr/bin:/bin"
        for folder in path.split(separator: ":") where !folder.isEmpty {
            let url = URL(fileURLWithPath: String(folder)).appendingPathComponent(name)
            if FileManager.default.isExecutableFile(atPath: url.path) { return url }
        }
        return nil
    }

    /// Run by Node: each file transpiled alone with its diagnostics asked for, which are the parser's; one line a
    /// problem, `file:line:column: message`, and exit 1 when there was any.
    static let source = #"""
    const ts = require(process.argv[2]);
    const fs = require('fs');
    let problems = 0;
    for (const file of process.argv.slice(3)) {
      const text = fs.readFileSync(file, 'utf8');
      const out = ts.transpileModule(text, {
        fileName: file,
        reportDiagnostics: true,
        compilerOptions: { jsx: ts.JsxEmit.Preserve, target: ts.ScriptTarget.ES2022, module: ts.ModuleKind.ESNext },
      });
      for (const d of out.diagnostics || []) {
        problems += 1;
        const at = d.file && d.start !== undefined ? d.file.getLineAndCharacterOfPosition(d.start) : null;
        const where = at ? `${file}:${at.line + 1}:${at.character + 1}` : file;
        console.log(`${where}: ${ts.flattenDiagnosticMessageText(d.messageText, ' ')}`);
      }
    }
    process.exit(problems ? 1 : 0);
    """#
}
