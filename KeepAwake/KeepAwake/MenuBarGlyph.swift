import AppKit

enum MenuBarGlyph {
    /// `MenuBarExtra` ignores SwiftUI `.font` / `.imageScale` on its label.
    /// Render an `NSImage` at an explicit point size instead.
    static func image(isActive: Bool) -> NSImage {
        let symbolName = isActive ? "cup.and.saucer.fill" : "cup.and.saucer"
        let base = NSImage(systemSymbolName: symbolName, accessibilityDescription: "KeepAwake")
            ?? NSImage(size: NSSize(width: 22, height: 20))

        let config = NSImage.SymbolConfiguration(pointSize: 17, weight: .medium)
            .applying(NSImage.SymbolConfiguration(scale: .large))

        guard let configured = base.withSymbolConfiguration(config) else {
            base.isTemplate = true
            return base
        }

        let image = configured.copy() as? NSImage ?? configured
        image.isTemplate = true
        // Ask the menu bar for enough room (default SF Symbol label is undersized).
        image.size = NSSize(width: 22, height: 20)
        return image
    }
}
