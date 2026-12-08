import Combine
import Foundation
import KeepAwakeCore

/// App-facing observable wrapper around session + login toggle.
@MainActor
final class AwakeKeeper: ObservableObject {
    private let session: AwakeSession
    private let launchAtLogin: LaunchAtLoginController
    private var expiryTimer: Timer?
    private var commandMonitor: CommandFileMonitor?

    init(
        session: AwakeSession? = nil,
        launchAtLogin: LaunchAtLoginController? = nil
    ) {
        let resolvedSession = session ?? AwakeSession(assertion: IOKitSleepAssertion())
        let resolvedLogin = launchAtLogin ?? LaunchAtLoginController(store: SMAppLaunchAtLogin())
        self.session = resolvedSession
        self.launchAtLogin = resolvedLogin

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
    }

    var isActive: Bool { session.isActive }
    var activeDuration: AwakeDuration? { session.activeDuration }
    var endsAt: Date? { session.endsAt }
    var statusText: String { session.statusText }
    var presets: [AwakeDuration] { AwakeDuration.presets }

    var isOpenAtLoginEnabled: Bool { launchAtLogin.isEnabled }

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
