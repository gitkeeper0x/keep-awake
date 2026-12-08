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
        // Same cup artwork as the green icon. Only the background is black.
        applyDockTile()
        DispatchQueue.main.async {
            self.applyDockTile()
        }
    }

    private func applyDockTile() {
        guard let icon = NSImage(named: "DockIcon") else { return }
        icon.isTemplate = false
        NSApp.applicationIconImage = icon
    }

    func applicationDockMenu(_ sender: NSApplication) -> NSMenu? {
        let menu = NSMenu()
        let close = NSMenuItem(title: "Close", action: #selector(closeDockIcon(_:)), keyEquivalent: "")
        close.target = self
        menu.addItem(close)
        return menu
    }

    @objc private func closeDockIcon(_ sender: Any?) {
        // Hide the Dock tile. The menu bar app and any awake session keep running.
        NSApp.setActivationPolicy(.accessory)
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        Task { @MainActor in
            for url in urls {
                KeepAwakeBridge.keeper?.apply(url: url)
            }
        }
    }
}
