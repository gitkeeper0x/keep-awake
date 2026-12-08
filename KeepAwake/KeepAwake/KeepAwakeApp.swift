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
            // Previous SF Symbol cup — slightly larger than default menu bar glyph.
            Image(systemName: keeper.isActive ? "cup.and.saucer.fill" : "cup.and.saucer")
                .symbolRenderingMode(.monochrome)
                .font(.system(size: 16, weight: .medium))
                .imageScale(.large)
                .opacity(keeper.isActive ? 1.0 : 0.55)
                .frame(width: 22, height: 18)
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
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        Task { @MainActor in
            for url in urls {
                KeepAwakeBridge.keeper?.apply(url: url)
            }
        }
    }
}
