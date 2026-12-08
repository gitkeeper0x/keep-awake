import Foundation
import IOKit.pwr_mgt

/// Holds an IOKit power assertion that prevents idle system sleep
/// while still allowing the display to sleep and the Mac to lock.
@MainActor
final class AwakeKeeper: ObservableObject {
    enum Duration: Equatable, Identifiable {
        case indefinite
        case minutes(Int)

        var id: String {
            switch self {
            case .indefinite: return "indefinite"
            case .minutes(let value): return "minutes-\(value)"
            }
        }

        var title: String {
            switch self {
            case .indefinite:
                return "Until turned off"
            case .minutes(let value) where value < 60:
                return "\(value) minutes"
            case .minutes(let value):
                let hours = value / 60
                return hours == 1 ? "1 hour" : "\(hours) hours"
            }
        }

        var timeInterval: TimeInterval? {
            switch self {
            case .indefinite: return nil
            case .minutes(let value): return TimeInterval(value * 60)
            }
        }
    }

    static let presets: [Duration] = [
        .indefinite,
        .minutes(15),
        .minutes(30),
        .minutes(60),
        .minutes(120),
        .minutes(240),
    ]

    @Published private(set) var isActive = false
    @Published private(set) var activeDuration: Duration?
    @Published private(set) var endsAt: Date?
    @Published var errorMessage: String?

    private var assertionID: IOPMAssertionID = 0
    private var expiryTask: Task<Void, Never>?

    func activate(_ duration: Duration) {
        deactivate(clearError: false)

        var newID: IOPMAssertionID = 0
        let reason = "KeepAwake: prevent idle sleep while display may sleep" as CFString

        // PreventUserIdleSystemSleep keeps the Mac awake for work,
        // downloads, and remote access, but does not block display sleep
        // or screen lock.
        let status = IOPMAssertionCreateWithName(
            kIOPMAssertionTypeNoIdleSleep as CFString,
            IOPMAssertionLevel(kIOPMAssertionLevelOn),
            reason,
            &newID
        )

        guard status == kIOReturnSuccess else {
            errorMessage = "Could not create sleep assertion (IOKit error \(status))."
            isActive = false
            activeDuration = nil
            endsAt = nil
            return
        }

        assertionID = newID
        isActive = true
        activeDuration = duration
        errorMessage = nil

        if let interval = duration.timeInterval {
            let deadline = Date().addingTimeInterval(interval)
            endsAt = deadline
            expiryTask = Task { [weak self] in
                let nanoseconds = UInt64(interval * 1_000_000_000)
                try? await Task.sleep(nanoseconds: nanoseconds)
                guard !Task.isCancelled else { return }
                await self?.deactivate()
            }
        } else {
            endsAt = nil
        }
    }

    func deactivate(clearError: Bool = true) {
        expiryTask?.cancel()
        expiryTask = nil

        if isActive {
            IOPMAssertionRelease(assertionID)
            assertionID = 0
        }

        isActive = false
        activeDuration = nil
        endsAt = nil
        if clearError {
            errorMessage = nil
        }
    }

    var statusText: String {
        guard isActive else { return "Off — Mac can sleep normally" }

        if let endsAt {
            let formatter = RelativeDateTimeFormatter()
            formatter.unitsStyle = .full
            let remaining = formatter.localizedString(for: endsAt, relativeTo: Date())
            return "On — sleeps \(remaining)"
        }

        return "On — until you turn it off"
    }

}
