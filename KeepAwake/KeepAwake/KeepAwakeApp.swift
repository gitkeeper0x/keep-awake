import AppKit
import KeepAwakeCore
import SwiftUI

extension Notification.Name {
    static let keepAwakeOpenURLs = Notification.Name("KeepAwakeOpenURLs")
    static let keepAwakeCommand = Notification.Name("KeepAwakeCommand")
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
        .onReceive(NotificationCenter.default.publisher(for: .keepAwakeCommand)) { note in
            guard let command = note.object as? WakeCommand else { return }
            keeper.apply(command)
        }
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

        DistributedNotificationCenter.default().addObserver(
            self,
            selector: #selector(handleDistributedCommand(_:)),
            name: Notification.Name(WakeRequestParser.distributedNotificationName),
            object: nil
        )
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        NotificationCenter.default.post(name: .keepAwakeOpenURLs, object: urls)
    }

    @objc private func handleDistributedCommand(_ note: Notification) {
        let info = note.userInfo ?? [:]
        let action = info["action"] as? String
        let minutes = info["minutes"] as? String
            ?? (info["minutes"] as? NSNumber).map(String.init(describing:))
        guard let command = WakeRequestParser.parse(action: action, minutes: minutes) else {
            return
        }
        NotificationCenter.default.post(name: .keepAwakeCommand, object: command)
    }
}
