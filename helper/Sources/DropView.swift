import AppKit

/// Nearly transparent drop target that accepts file promises.
final class DropView: NSView {
    var onDrop: (([NSFilePromiseReceiver]) -> Void)?
    private var isTargeted = false { didSet { needsDisplay = true } }

    override init(frame: NSRect) {
        super.init(frame: frame)
        registerForDraggedTypes(NSFilePromiseReceiver.readableDraggedTypes.map { .init($0) })
    }

    required init?(coder: NSCoder) { fatalError("not used") }

    override func draw(_ dirtyRect: NSRect) {
        // Fully transparent pixels would not receive drag events.
        NSColor.black.withAlphaComponent(isTargeted ? 0.25 : 0.02).setFill()
        bounds.fill()
        guard isTargeted else { return }

        let outline = NSBezierPath(roundedRect: bounds.insetBy(dx: 4, dy: 4), xRadius: 10, yRadius: 10)
        outline.lineWidth = 4
        NSColor.controlAccentColor.setStroke()
        outline.stroke()

        let hint = NSAttributedString(string: dropHint, attributes: [
            .font: NSFont.systemFont(ofSize: 22, weight: .semibold),
            .foregroundColor: NSColor.white,
        ])
        hint.draw(at: NSPoint(x: bounds.midX - hint.size().width / 2, y: bounds.midY))
    }

    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
        isTargeted = true
        return .copy
    }

    override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation { .copy }

    override func draggingExited(_ sender: NSDraggingInfo?) { isTargeted = false }

    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        isTargeted = false
        let promises = sender.draggingPasteboard
            .readObjects(forClasses: [NSFilePromiseReceiver.self]) as? [NSFilePromiseReceiver] ?? []
        log("dropped \(promises.count) promise(s)")
        guard !promises.isEmpty else { return false }
        onDrop?(promises)
        return true
    }
}
