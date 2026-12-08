import AppKit
import Combine
import Foundation
import KeepAwakeCore

/// App-facing observable wrapper around session + login toggle + wake policy.
@MainActor
final class AwakeKeeper: ObservableObject {
    private let session: AwakeSession
    private let launchAtLogin: LaunchAtLoginController
    private var expiryTimer: Timer?
    private var commandMonitor: CommandFileMonitor?
    private var wakeObserver: NSObjectProtocol?

    private let wakePolicy: WakePolicy

    init(
        session: AwakeSession? = nil,
        launchAtLogin: LaunchAtLoginController? = nil,
        wakePolicy: WakePolicy = AppDefaults.wakePolicy
    ) {
        let resolvedSession = session ?? AwakeSession(assertion: IOKitSleepAssertion())
        let resolvedLogin = launchAtLogin ?? LaunchAtLoginController(store: SMAppLaunchAtLogin())
        self.session = resolvedSession
        self.launchAtLogin = resolvedLogin
        self.wakePolicy = wakePolicy

        let notify: () -> Void = { [weak self] in
            Task { @MainActor in
                self?.objectWillChange.send()
                self?.resyncExpiryTimer()
            }
        }
        resolvedSession.onChange = notify
        resolvedLogin.onChange = notify

        let monitor = CommandFileMonitor { [weak self] command in
            self?.apply(command)
        }
        monitor.start()
        commandMonitor = monitor
        KeepAwakeBridge.keeper = self

        wakeObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.handleSystemWake()
            }
        }

        activate(AppDefaults.durationOnLaunch)
#if DEBUG
        isDockIconVisible = true
#else
        isDockIconVisible = false
#endif
    }

    deinit {
        if let wakeObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(wakeObserver)
        }
    }

    var isActive: Bool { session.isActive }
    var activeDuration: AwakeDuration? { session.activeDuration }
    var endsAt: Date? { session.endsAt }
    var statusText: String { session.statusText }
    var presets: [AwakeDuration] { AwakeDuration.presets }

    var isOpenAtLoginEnabled: Bool { launchAtLogin.isEnabled }

    /// False after the Dock icon is closed. The menu shows Show Icon in that case.
    @Published private(set) var isDockIconVisible = false

    var errorMessage: String? {
        session.errorMessage ?? launchAtLogin.errorMessage
    }

    func activate(_ duration: AwakeDuration) {
        session.activate(duration)
    }

    func deactivate() {
        session.deactivate()
    }

    func setOpenAtLogin(_ enabled: Bool) {
        launchAtLogin.setEnabled(enabled)
    }

    func showDockIcon() {
        NSApp.setActivationPolicy(.regular)
        if let icon = NSImage(named: "DockIcon") {
            icon.isTemplate = false
            NSApp.applicationIconImage = icon
        }
        NSApp.activate(ignoringOtherApps: true)
        isDockIconVisible = true
    }

    func hideDockIcon() {
        NSApp.setActivationPolicy(.accessory)
        isDockIconVisible = false
    }

    func apply(_ command: WakeCommand) {
        switch command {
        case .on(let duration):
            activate(duration)
        case .off:
            deactivate()
        }
    }

    func apply(url: URL) {
        guard let command = WakeRequestParser.parse(url: url) else { return }
        apply(command)
    }

    /// After macOS wakes: apply a pending CLI command. If nothing is holding
    /// the Mac awake, start the default 30-minute session.
    func handleSystemWake() {
        commandMonitor?.pollNow()
        guard let command = wakePolicy.commandOnSystemWake(sessionIsActive: isActive) else { return }
        apply(command)
    }

    private func resyncExpiryTimer() {
        expiryTimer?.invalidate()
        expiryTimer = nil

        guard let endsAt = session.endsAt, session.isActive else { return }
        let interval = endsAt.timeIntervalSinceNow
        guard interval > 0 else {
            session.expireIfNeeded()
            return
        }

        expiryTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: false) { [weak self] _ in
            Task { @MainActor in
                self?.session.expireIfNeeded()
            }
        }
    }
}
