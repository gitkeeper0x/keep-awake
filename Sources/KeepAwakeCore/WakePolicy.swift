import Foundation

/// What KeepAwake should do when the Mac wakes from sleep.
public struct WakePolicy: Equatable, Sendable {
    public var stayAwakeOnSystemWake: Bool
    public var onWakeDuration: AwakeDuration

    public init(
        stayAwakeOnSystemWake: Bool = true,
        onWakeDuration: AwakeDuration = .minutes(30)
    ) {
        self.stayAwakeOnSystemWake = stayAwakeOnSystemWake
        self.onWakeDuration = onWakeDuration
    }

    /// Command to apply after the Mac wakes.
    /// An already-active session (for example **Until turned off**) is left alone.
    public func commandOnSystemWake(sessionIsActive: Bool) -> WakeCommand? {
        guard stayAwakeOnSystemWake, !sessionIsActive else { return nil }
        return .on(onWakeDuration)
    }
}

/// Defaults the menu bar app applies. Covered by unit tests.
public enum AppDefaults {
    public static let durationOnLaunch: AwakeDuration = .indefinite
    public static let wakePolicy = WakePolicy()
}
