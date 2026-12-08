import Foundation

/// Port for registering the app as a login item (SMAppService on macOS).
public protocol LaunchAtLoginControlling: AnyObject {
    var isEnabled: Bool { get }
    func setEnabled(_ enabled: Bool) throws
}

/// Testable controller for the Open at Login toggle.
public final class LaunchAtLoginController: @unchecked Sendable {
    public private(set) var isEnabled: Bool
    public private(set) var errorMessage: String?

    public var onChange: (() -> Void)?

    private let store: LaunchAtLoginControlling

    public init(store: LaunchAtLoginControlling) {
        self.store = store
        self.isEnabled = store.isEnabled
    }

    public func setEnabled(_ enabled: Bool) {
        do {
            try store.setEnabled(enabled)
            isEnabled = store.isEnabled
            errorMessage = nil
        } catch {
            isEnabled = store.isEnabled
            errorMessage = "Could not update Open at Login (\(error.localizedDescription))."
        }
        onChange?()
    }

    public func refresh() {
        isEnabled = store.isEnabled
        onChange?()
    }
}
