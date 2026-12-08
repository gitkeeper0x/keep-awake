import AppKit

enum MenuBarGlyph {
    /// MenuBarExtra ignores SwiftUI font modifiers. 13pt matches neighboring
    /// menu-bar symbols (Launchpad, clock) more closely than 17pt.
    static func image(isActive: Bool) -> NSImage {
        let symbolName = isActive ? "cup.and.saucer.fill" : "cup.and.saucer"
        let base = NSImage(systemSymbolName: symbolName, accessibilityDescription: "KeepAwake")
            ?? NSImage(size: NSSize(width: 16, height: 16))

        let config = NSImage.SymbolConfiguration(pointSize: 13, weight: .regular)
        guard let configured = base.withSymbolConfiguration(config) else {
            base.isTemplate = true
            return base
        }

        let image = configured.copy() as? NSImage ?? configured
        image.isTemplate = true
        return image
    }
}
