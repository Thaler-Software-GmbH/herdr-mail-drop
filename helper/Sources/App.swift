import AppKit

/// Notices when a file promise is being dragged and covers Herdr with a drop target.
final class App: NSObject, NSApplicationDelegate {
    private var panels: [NSPanel] = []
    private var dragTimer: Timer?
    private var mouseMonitor: Any?
    private let dragPasteboard = NSPasteboard(name: .drag)
    private let receiver = PromiseReceiver()

    func applicationDidFinishLaunching(_ notification: Notification) {
        try? FileManager.default.createDirectory(at: inbox, withIntermediateDirectories: true, attributes: privateFolder)
        try? FileManager.default.setAttributes(privateFolder, ofItemAtPath: dataFolder.path)

        receiver.onFiles = pasteIntoHerdr
        mouseMonitor = NSEvent.addGlobalMonitorForEvents(matching: .leftMouseDown) { [weak self] _ in
            self?.watchDrag()
        }
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didTerminateApplicationNotification, object: nil, queue: .main
        ) { note in
            let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
            if app?.bundleIdentifier == herdrBundleID { NSApp.terminate(nil) }
        }
        log("started, monitor=\(mouseMonitor != nil)")
    }

    /// Watches the drag pasteboard, but only while the mouse button is down.
    private func watchDrag() {
        dragTimer?.invalidate()
        hidePanels()
        let initialCount = dragPasteboard.changeCount
        let timer = Timer(timeInterval: 0.05, repeats: true) { [weak self] timer in
            guard let self else { return }
            guard isMouseDown else {
                timer.invalidate()
                // The drop reaches the panel shortly after the button is released.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    if !isMouseDown { self.hidePanels() }
                }
                return
            }
            if self.panels.isEmpty, self.dragPasteboard.changeCount != initialCount, self.isPromiseDrag {
                log("promise drag detected")
                self.showPanels()
            }
        }
        dragTimer = timer
        RunLoop.main.add(timer, forMode: .common)
    }

    /// Finished files are left alone: Herdr accepts those itself.
    private var isPromiseDrag: Bool {
        let types = Set((dragPasteboard.types ?? []).map(\.rawValue))
        return !types.isDisjoint(with: NSFilePromiseReceiver.readableDraggedTypes)
            && types.isDisjoint(with: ["public.file-url", "NSFilenamesPboardType"])
    }

    private func showPanels() {
        for window in herdrWindows() {
            let panel = NSPanel(contentRect: window.frame, styleMask: [.borderless, .nonactivatingPanel],
                                backing: .buffered, defer: false)
            panel.isOpaque = false
            panel.backgroundColor = .clear
            panel.hasShadow = false
            panel.hidesOnDeactivate = false
            panel.isReleasedWhenClosed = false
            panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]

            let view = DropView(frame: NSRect(origin: .zero, size: window.frame.size))
            view.onDrop = { [weak self] in self?.receiver.receive($0) }
            panel.contentView = view
            // Directly above Herdr, so windows in front of it stay usable.
            panel.order(.above, relativeTo: window.number)
            panels.append(panel)
        }
        log("drop targets: \(panels.count)")
    }

    private func hidePanels() {
        panels.forEach { $0.orderOut(nil) }
        panels = []
    }
}

private var isMouseDown: Bool { NSEvent.pressedMouseButtons & 1 != 0 }

/// Herdr's normal windows on screen, in AppKit coordinates (origin at the bottom left).
private func herdrWindows() -> [(number: Int, frame: NSRect)] {
    guard let pid = runningHerdr()?.processIdentifier,
          let screenTop = NSScreen.screens.first?.frame.maxY,
          let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements],
                                                   kCGNullWindowID) as? [[String: Any]]
    else { return [] }

    return windows.compactMap { info in
        guard info[kCGWindowOwnerPID as String] as? pid_t == pid,
              info[kCGWindowLayer as String] as? Int == 0,
              let number = info[kCGWindowNumber as String] as? Int,
              let bounds = info[kCGWindowBounds as String] as? NSDictionary,
              let rect = CGRect(dictionaryRepresentation: bounds),
              rect.width > 200, rect.height > 150
        else { return nil }
        return (number, NSRect(x: rect.minX, y: screenTop - rect.maxY, width: rect.width, height: rect.height))
    }
}
