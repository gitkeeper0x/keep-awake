import AppKit

enum MenuBarGlyph {
    /// Apple menu-bar icons are 18×18 pt template images.
    private static let canvas = NSSize(width: 18, height: 18)

    static func image(isActive: Bool) -> NSImage {
        let canvas = NSImage(size: Self.canvas)
        canvas.lockFocus()

        let cupHeight: CGFloat = isActive ? 12 : 14
        let cupWidth: CGFloat = isActive ? 14 : 16
        let cupRect = NSRect(
            x: (Self.canvas.width - cupWidth) / 2,
            y: isActive ? 0.5 : (Self.canvas.height - cupHeight) / 2,
            width: cupWidth,
            height: cupHeight
        )
        symbol(isActive ? "cup.and.saucer.fill" : "cup.and.saucer")
            .draw(in: cupRect)

        if isActive {
            drawSteam(in: NSRect(x: 4, y: 12.2, width: 10, height: 5.2))
        }

        canvas.unlockFocus()
        canvas.isTemplate = true
        return canvas
    }

    private static func symbol(_ name: String) -> NSImage {
        let base = NSImage(systemSymbolName: name, accessibilityDescription: "KeepAwake")
            ?? NSImage(size: NSSize(width: 16, height: 16))
        let config = NSImage.SymbolConfiguration(pointSize: 13, weight: .regular)
        let image = base.withSymbolConfiguration(config) ?? base
        image.isTemplate = true
        return image
    }

    /// Three short steam strokes. Black + alpha so the menu bar can tint the template.
    private static func drawSteam(in rect: NSRect) {
        NSColor.black.setStroke()
        let path = NSBezierPath()
        path.lineWidth = 1
        path.lineCapStyle = .round
        path.lineJoinStyle = .round

        let slots: [CGFloat] = [0.18, 0.50, 0.82]
        for (index, slot) in slots.enumerated() {
            let x = rect.minX + rect.width * slot
            let lift: CGFloat = index == 1 ? 0.6 : 0
            path.move(to: NSPoint(x: x, y: rect.minY))
            path.curve(
                to: NSPoint(x: x, y: rect.maxY - lift),
                controlPoint1: NSPoint(x: x - 1.3, y: rect.minY + rect.height * 0.45),
                controlPoint2: NSPoint(x: x + 1.3, y: rect.minY + rect.height * 0.7)
            )
        }
        path.stroke()
    }
}
