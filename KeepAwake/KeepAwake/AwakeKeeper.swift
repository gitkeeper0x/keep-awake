import Combine
import Foundation
import KeepAwakeCore

/// App-facing observable wrapper around `AwakeSession` + IOKit.
@MainActor
final class AwakeKeeper: ObservableObject {
    private let session: AwakeSession
    private var expiryTimer: Timer?

    init(session: AwakeSession? = nil) {
        let resolved = session ?? AwakeSession(assertion: IOKitSleepAssertion())
        self.session = resolved
        resolved.onChange = { [weak self] in
            Task { @MainActor in
                self?.objectWillChange.send()
                self?.resyncExpiryTimer()
            }
        }
    }

    var isActive: Bool { session.isActive }
    var activeDuration: AwakeDuration? { session.activeDuration }
    var endsAt: Date? { session.endsAt }
    var errorMessage: String? { session.errorMessage }
    var statusText: String { session.statusText }

    var presets: [AwakeDuration] { AwakeDuration.presets }

    func activate(_ duration: AwakeDuration) {
        session.activate(duration)
    }

    func deactivate() {
        session.deactivate()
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
