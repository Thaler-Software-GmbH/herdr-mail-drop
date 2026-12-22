import AppKit

/// Pastes the file paths into Herdr's focused terminal, without Enter.
/// Herdr reads them from the clipboard, whose content is restored afterwards.
func pasteIntoHerdr(_ files: [URL]) {
    let clipboard = NSPasteboard.general
    let previous = copyItems(of: clipboard)
    clipboard.clearContents()
    clipboard.writeObjects(files as [NSURL])
    // Asks clipboard managers not to record this.
    clipboard.addTypes([.init("org.nspasteboard.TransientType")], owner: nil)
    let ownCount = clipboard.changeCount

    func restore() {
        // Only if nothing else was copied in the meantime.
        guard clipboard.changeCount == ownCount else { return }
        clipboard.clearContents()
        if !previous.isEmpty { clipboard.writeObjects(previous) }
    }

    let process = Process()
    process.executableURL = herdrCLI
    process.arguments = ["do", "terminal.paste"]
    process.standardOutput = FileHandle.nullDevice
    process.standardError = FileHandle.nullDevice
    process.terminationHandler = { process in
        if process.terminationStatus == 0 {
            log("pasted \(files.count) file(s)")
        } else {
            fail("herdr-app returned \(process.terminationStatus)")
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { restore() }
    }
    do {
        try process.run()
    } catch {
        fail("could not run herdr-app")
        restore()
    }
    runningHerdr()?.activate()
}

private func copyItems(of pasteboard: NSPasteboard) -> [NSPasteboardItem] {
    (pasteboard.pasteboardItems ?? []).map { item in
        let copy = NSPasteboardItem()
        for type in item.types {
            if let data = item.data(forType: type) { copy.setData(data, forType: type) }
        }
        return copy
    }
}
