import AppKit

/// Saves promised files into a new private folder and reports them once they are complete.
final class PromiseReceiver {
    var onFiles: (([URL]) -> Void)?
    private let queue = OperationQueue()

    func receive(_ promises: [NSFilePromiseReceiver]) {
        let folder = inbox.appendingPathComponent(UUID().uuidString.prefix(8).lowercased())
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true, attributes: privateFolder)
        } catch {
            fail("could not create the inbox folder")
            return
        }
        for promise in promises {
            promise.receivePromisedFiles(atDestination: folder, options: [:], operationQueue: queue) { _, error in
                if let error = error as NSError? {
                    log("promise error: \(error.domain) \(error.code)")
                } else {
                    log("file delivered")
                }
            }
        }
        waitForFiles(in: folder, expected: promises.count)
    }

    /// How often the callback above runs depends on the source app, so this
    /// waits until the files in the folder have stopped growing.
    private func waitForFiles(in folder: URL, expected: Int) {
        let start = Date()
        var lastSize = -1
        var stableChecks = 0
        let timer = Timer(timeInterval: 0.2, repeats: true) { [weak self] timer in
            let files = (try? FileManager.default.contentsOfDirectory(
                at: folder, includingPropertiesForKeys: nil, options: .skipsHiddenFiles)) ?? []
            let sizes = files.map { file in
                (try? FileManager.default.attributesOfItem(atPath: file.path)[.size] as? Int) ?? 0
            }
            let size = sizes.reduce(0, +)
            let isStable = size == lastSize && !files.isEmpty && !sizes.contains(0)
            stableChecks = isStable ? stableChecks + 1 : 0
            lastSize = size

            // 0.6 seconds when everything arrived, 5 seconds when files are missing.
            if stableChecks >= (files.count >= expected ? 3 : 25) {
                timer.invalidate()
                self?.onFiles?(files.map(removingControlCharacters).sorted { $0.path < $1.path })
            } else if Date().timeIntervalSince(start) > 60 {
                timer.invalidate()
                fail("timeout, \(files.count) of \(expected) file(s)")
            }
        }
        RunLoop.main.add(timer, forMode: .common)
    }
}

/// Herdr rejects paths with control characters, which mail subjects can contain.
private func removingControlCharacters(_ file: URL) -> URL {
    let name = file.lastPathComponent
    let clean = name.components(separatedBy: .controlCharacters).joined(separator: " ")
    guard clean != name else { return file }
    let target = file.deletingLastPathComponent().appendingPathComponent(clean)
    do {
        try FileManager.default.moveItem(at: file, to: target)
        return target
    } catch {
        return file
    }
}
