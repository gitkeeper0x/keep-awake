import Foundation

/// What KeepAwake should do when the Mac wakes from sleep.
public struct WakePolicy: Equatable, Sendable {
    public var stayAwakeOnSystemWake: Bool
    public var onWakeDuration: AwakeDuration

    public init(
        stayAwakeOnSystemWake: Bool = false,
        onWakeDuration: AwakeDuration = .minutes(30)
    ) {
        self.stayAwakeOnSystemWake = stayAwakeOnSystemWake
        self.onWakeDuration = onWakeDuration
    }

    /// Command to apply after `NSWorkspace.didWake`, if any.
    public func commandOnSystemWake() -> WakeCommand? {
        guard stayAwakeOnSystemWake else { return nil }
        return .on(onWakeDuration)
    }
}
