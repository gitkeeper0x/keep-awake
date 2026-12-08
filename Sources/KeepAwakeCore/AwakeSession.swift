import Foundation

/// Pure session state machine for KeepAwake.
///
/// Owns activate / deactivate / expiry rules. Platform code supplies a
/// `SleepAssertionControlling` implementation and drives timers.
public final class AwakeSession: @unchecked Sendable {
    public private(set) var isActive = false
    public private(set) var activeDuration: AwakeDuration?
    public private(set) var endsAt: Date?
    public private(set) var errorMessage: String?

    public var onChange: (() -> Void)?

    private let assertion: SleepAssertionControlling
    private let now: () -> Date
    private var token: AssertionToken?

    public init(
        assertion: SleepAssertionControlling,
        now: @escaping () -> Date = Date.init
    ) {
        self.assertion = assertion
        self.now = now
    }

    public func activate(_ duration: AwakeDuration) {
        deactivate(clearError: false)

        do {
            let acquired = try assertion.acquire(
                reason: "KeepAwake: prevent idle sleep while display may sleep"
            )
            token = acquired
            isActive = true
            activeDuration = duration
            errorMessage = nil

            if let interval = duration.timeInterval {
                endsAt = now().addingTimeInterval(interval)
            } else {
                endsAt = nil
            }
        } catch {
            token = nil
            isActive = false
            activeDuration = nil
            endsAt = nil
            errorMessage = "Could not create sleep assertion (\(error.localizedDescription))."
        }

        onChange?()
    }

    public func deactivate(clearError: Bool = true) {
        if let token {
            assertion.release(token)
            self.token = nil
        }

        isActive = false
        activeDuration = nil
        endsAt = nil
        if clearError {
            errorMessage = nil
        }
        onChange?()
    }

    /// Call when a timer fires or the clock advances in tests.
    public func expireIfNeeded() {
        guard isActive, let endsAt else { return }
        if now() >= endsAt {
            deactivate()
        }
    }

    public var statusText: String {
        guard isActive else { return "Off — Mac can sleep normally" }

        if let endsAt {
            let remaining = max(0, endsAt.timeIntervalSince(now()))
            return "On — sleeps in \(Self.formatRemaining(remaining))"
        }

        return "On — until you turn it off"
    }

    static func formatRemaining(_ interval: TimeInterval) -> String {
        let totalSeconds = Int(interval.rounded())
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60

        if hours > 0 && minutes > 0 {
            let hourUnit = hours == 1 ? "hour" : "hours"
            let minuteUnit = minutes == 1 ? "minute" : "minutes"
            return "\(hours) \(hourUnit) \(minutes) \(minuteUnit)"
        }
        if hours > 0 {
            return hours == 1 ? "1 hour" : "\(hours) hours"
        }
        if minutes > 0 {
            return minutes == 1 ? "1 minute" : "\(minutes) minutes"
        }
        return "less than a minute"
    }
}
