import AppKit
import KeepAwakeCore
import SwiftUI

extension Notification.Name {
    static let keepAwakeOpenURLs = Notification.Name("KeepAwakeOpenURLs")
}

@main
struct KeepAwakeApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var keeper = AwakeKeeper()

    var body: some Scene {
        MenuBarExtra {
            MenuBarContent(keeper: keeper)
        } label: {
            Image(systemName: keeper.isActive ? "cup.and.saucer.fill" : "cup.and.saucer")
                .symbolRenderingMode(.monochrome)
                .accessibilityLabel(keeper.isActive ? "KeepAwake on" : "KeepAwake off")
        }
        .menuBarExtraStyle(.menu)
        .onReceive(NotificationCenter.default.publisher(for: .keepAwakeOpenURLs)) { note in
            guard let urls = note.object as? [URL] else { return }
            for url in urls {
                keeper.apply(url: url)
            }
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
#if DEBUG
        // Show in the Dock while running from Xcode so launch is obvious.
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
#else
        NSApp.setActivationPolicy(.accessory)
#endif
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        NotificationCenter.default.post(name: .keepAwakeOpenURLs, object: urls)
    }
}
