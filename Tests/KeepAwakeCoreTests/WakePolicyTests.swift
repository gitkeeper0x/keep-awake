import XCTest
@testable import KeepAwakeCore

final class WakePolicyTests: XCTestCase {
    func testDisabledReturnsNil() {
        let policy = WakePolicy(stayAwakeOnSystemWake: false)
        XCTAssertNil(policy.commandOnSystemWake())
    }

    func testEnabledReturnsOnDuration() {
        let policy = WakePolicy(
            stayAwakeOnSystemWake: true,
            onWakeDuration: .minutes(30)
        )
        XCTAssertEqual(policy.commandOnSystemWake(), .on(.minutes(30)))
    }
}
