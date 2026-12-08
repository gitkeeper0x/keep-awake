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
        // Dock caches the old green icon by bundle id. Set the tile directly
        // from a pre-rounded black-and-white image so this launch is not green.
        if let icon = NSImage(named: "DockIcon") {
            icon.size = NSSize(width: 512, height: 512)
            NSApp.applicationIconImage = icon
        }
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        Task { @MainActor in
            for url in urls {
                KeepAwakeBridge.keeper?.apply(url: url)
            }
        }
    }
}
