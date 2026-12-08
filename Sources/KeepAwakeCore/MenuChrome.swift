import Foundation

/// What the menu bar shows. The Dock tile and the awake session are independent:
/// hiding the Dock icon does not turn the session off, and steam follows the session.
public struct MenuChrome: Equatable, Sendable {
    public let showsSteam: Bool
    public let showsDockRestore: Bool

    public init(sessionIsActive: Bool, dockIconVisible: Bool) {
        showsSteam = sessionIsActive
        showsDockRestore = !dockIconVisible
    }
}
