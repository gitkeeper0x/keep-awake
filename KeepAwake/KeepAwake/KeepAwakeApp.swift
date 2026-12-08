import AppKit
import KeepAwakeCore
import SwiftUI

enum KeepAwakeBridge {
    @MainActor static weak var keeper: AwakeKeeper?
}

@main
struct KeepAwakeApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var keeper = AwakeKeeper()

    var body: some Scene {
        MenuBarExtra {
            MenuBarContent(keeper: keeper)
        } label: {
            Image(nsImage: MenuBarGlyph.image(isActive: keeper.isActive))
                .accessibilityLabel(keeper.isActive ? "KeepAwake on" : "KeepAwake off")
        }
        .menuBarExtraStyle(.menu)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
#if DEBUG
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
#else
        NSApp.setActivationPolicy(.accessory)
#endif
        // The Dock keeps a green icon cached for the old bundle id. Paint the
        // tile from this process so the running app is black and white.
        applyDockTile()
        DispatchQueue.main.async {
            self.applyDockTile()
        }
    }

    private func applyDockTile() {
        let icon = DockTile.image()
        icon.size = NSSize(width: 1024, height: 1024)
        NSApp.applicationIconImage = icon
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        Task { @MainActor in
            for url in urls {
                KeepAwakeBridge.keeper?.apply(url: url)
            }
        }
    }
}

enum DockTile {
    static func image() -> NSImage {
        let side: CGFloat = 1024
        let image = NSImage(size: NSSize(width: side, height: side), flipped: false) { _ in
            NSColor.clear.setFill()
            NSRect(x: 0, y: 0, width: side, height: side).fill()

            let shape = NSBezierPath(
                roundedRect: NSRect(x: 0, y: 0, width: side, height: side),
                xRadius: side * 0.2237,
                yRadius: side * 0.2237
            )
            NSColor.black.setFill()
            shape.fill()

            NSColor.white.setFill()
            NSColor.white.setStroke()
            NSBezierPath(ovalIn: box(0.26, 0.20, 0.74, 0.32, side: side)).fill()
            cupBody(side: side).fill()

            let handle = NSBezierPath()
            handle.lineWidth = side * 0.028
            handle.lineCapStyle = .round
            let handleRect = box(0.60, 0.40, 0.78, 0.56, side: side)
            handle.appendArc(
                withCenter: NSPoint(x: handleRect.midX, y: handleRect.midY),
                radius: min(handleRect.width, handleRect.height) * 0.5,
                startAngle: 300,
                endAngle: 60,
                clockwise: false
            )
            handle.stroke()
            cupBody(side: side).fill()

            let steam = NSBezierPath()
            steam.lineWidth = side * 0.022
            steam.lineCapStyle = .round
            let wisps: [(CGFloat, CGFloat)] = [(0.42, 0.4), (0.50, 1.7), (0.58, 2.8)]
            for (cx, phase) in wisps {
                for step in 0..<18 {
                    let u = CGFloat(step) / 17
                    let y = 0.68 + u * 0.16
                    let x = cx + CGFloat(sin(Double(u) * Double.pi + Double(phase))) * 0.018
                    let point = NSPoint(x: x * side, y: y * side)
                    if step == 0 {
                        steam.move(to: point)
                    } else {
                        steam.line(to: point)
                    }
                }
            }
            steam.stroke()
            return true
        }
        image.isTemplate = false
        return image
    }

    private static func cupBody(side: CGFloat) -> NSBezierPath {
        NSBezierPath(
            roundedRect: box(0.34, 0.30, 0.66, 0.64, side: side),
            xRadius: side * 0.055,
            yRadius: side * 0.055
        )
    }

    private static func box(_ x0: CGFloat, _ y0: CGFloat, _ x1: CGFloat, _ y1: CGFloat, side: CGFloat) -> NSRect {
        NSRect(x: x0 * side, y: y0 * side, width: (x1 - x0) * side, height: (y1 - y0) * side)
    }
}
