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
                .id(keeper.isActive)
                .accessibilityLabel(keeper.isActive ? "KeepAwake on" : "KeepAwake off")
        }
        .menuBarExtraStyle(.menu)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        Task { @MainActor in
#if DEBUG
            KeepAwakeBridge.keeper?.showDockIcon()
#else
            KeepAwakeBridge.keeper?.hideDockIcon()
#endif
        }
    }

    func applicationDockMenu(_ sender: NSApplication) -> NSMenu? {
        let menu = NSMenu()
        let close = NSMenuItem(title: "Close", action: #selector(closeDockIcon(_:)), keyEquivalent: "")
        close.target = self
        menu.addItem(close)
        return menu
    }

    @objc private func closeDockIcon(_ sender: Any?) {
        Task { @MainActor in
            KeepAwakeBridge.keeper?.hideDockIcon()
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
