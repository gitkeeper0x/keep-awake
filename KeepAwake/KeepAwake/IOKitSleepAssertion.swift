import Foundation
import IOKit.pwr_mgt
import KeepAwakeCore

enum SleepAssertionError: LocalizedError {
    case createFailed(IOReturn)

    var errorDescription: String? {
        switch self {
        case .createFailed(let status):
            return "IOKit error \(status)"
        }
    }
}

/// macOS adapter: `PreventUserIdleSystemSleep` via IOKit.
final class IOKitSleepAssertion: SleepAssertionControlling {
    func acquire(reason: String) throws -> AssertionToken {
        var assertionID: IOPMAssertionID = 0
        let status = IOPMAssertionCreateWithName(
            kIOPMAssertionTypeNoIdleSleep as CFString,
            IOPMAssertionLevel(kIOPMAssertionLevelOn),
            reason as CFString,
            &assertionID
        )
        guard status == kIOReturnSuccess else {
            throw SleepAssertionError.createFailed(status)
        }
        return AssertionToken(id: assertionID)
    }

    func release(_ token: AssertionToken) {
        IOPMAssertionRelease(IOPMAssertionID(token.id))
    }
}
