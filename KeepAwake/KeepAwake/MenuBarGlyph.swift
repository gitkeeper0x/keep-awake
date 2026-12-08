import AppKit

enum MenuBarGlyph {
    /// Menu bar slot. The artwork is the Dock cup and steam, with the black tile removed.
    private static let canvas = NSSize(width: 18, height: 18)

    static func image(isActive: Bool) -> NSImage {
        let name = isActive ? "MenuBarIconOn" : "MenuBarIcon"
        let image = (NSImage(named: name) ?? NSImage(size: canvas)).copy() as? NSImage
            ?? NSImage(size: canvas)
        image.isTemplate = true
        image.size = canvas
        return image
    }
}
