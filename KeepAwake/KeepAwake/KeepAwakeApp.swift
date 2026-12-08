import AppKit
import KeepAwakeCore
import SwiftUI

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
        .onAppear {
            appDelegate.attach(keeper: keeper)
        }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var keeper: AwakeKeeper?
    private var commandMonitor: CommandFileMonitor?

    func applicationDidFinishLaunching(_ notification: Notification) {
#if DEBUG
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
#else
        NSApp.setActivationPolicy(.accessory)
#endif
    }

    func attach(keeper: AwakeKeeper) {
        self.keeper = keeper
        let monitor = CommandFileMonitor { [weak self] command in
            self?.keeper?.apply(command)
        }
        monitor.start()
        commandMonitor = monitor
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
            keeper?.apply(url: url)
        }
    }
}
