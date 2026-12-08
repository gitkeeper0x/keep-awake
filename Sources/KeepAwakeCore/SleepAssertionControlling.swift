import Foundation

/// Opaque handle returned when a sleep assertion is acquired.
public struct AssertionToken: Equatable, Sendable {
    public let id: UInt32

    public init(id: UInt32) {
        self.id = id
    }
}

/// Port for platform-specific power assertions (IOKit on macOS).
public protocol SleepAssertionControlling: AnyObject {
    func acquire(reason: String) throws -> AssertionToken
    func release(_ token: AssertionToken)
}
