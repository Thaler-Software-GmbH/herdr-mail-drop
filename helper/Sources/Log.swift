import AppKit

private let logQueue = DispatchQueue(label: "log")

/// Appends a line to log.txt. Never pass subjects or file names.
func log(_ message: String) {
    let line = "\(ISO8601DateFormatter().string(from: Date())) \(message)\n"
    logQueue.async {
        if !FileManager.default.fileExists(atPath: logFile.path) {
            FileManager.default.createFile(atPath: logFile.path, contents: nil, attributes: [.posixPermissions: 0o600])
        }
        guard let handle = try? FileHandle(forWritingTo: logFile) else { return }
        defer { try? handle.close() }
        _ = try? handle.seekToEnd()
        try? handle.write(contentsOf: Data(line.utf8))
    }
}

/// Logs an error and beeps.
func fail(_ message: String) {
    log("error: \(message)")
    NSSound.beep()
}
