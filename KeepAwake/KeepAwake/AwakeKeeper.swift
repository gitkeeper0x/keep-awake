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

    @Published private(set) var wakePolicy: WakePolicy {
        didSet { Self.persist(wakePolicy) }
    }

    init(
        session: AwakeSession? = nil,
        launchAtLogin: LaunchAtLoginController? = nil,
        wakePolicy: WakePolicy? = nil
    ) {
        let resolvedSession = session ?? AwakeSession(assertion: IOKitSleepAssertion())
        let resolvedLogin = launchAtLogin ?? LaunchAtLoginController(store: SMAppLaunchAtLogin())
        self.session = resolvedSession
        self.launchAtLogin = resolvedLogin
        self.wakePolicy = wakePolicy ?? Self.loadPolicy()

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
    var stayAwakeOnSystemWake: Bool { wakePolicy.stayAwakeOnSystemWake }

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

    func setStayAwakeOnSystemWake(_ enabled: Bool) {
        var next = wakePolicy
        next.stayAwakeOnSystemWake = enabled
        wakePolicy = next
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

    /// After macOS wakes (including network wake): apply pending CLI command,
    /// then optionally hold the Mac awake so bots can connect and work.
    func handleSystemWake() {
        commandMonitor?.pollNow()
        if let command = wakePolicy.commandOnSystemWake() {
            apply(command)
        }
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

    private static let policyKey = "wakePolicy.stayAwakeOnSystemWake"

    private static func loadPolicy() -> WakePolicy {
        WakePolicy(
            stayAwakeOnSystemWake: UserDefaults.standard.bool(forKey: policyKey),
            onWakeDuration: .minutes(30)
        )
    }

    private static func persist(_ policy: WakePolicy) {
        UserDefaults.standard.set(policy.stayAwakeOnSystemWake, forKey: policyKey)
    }
}
