import XCTest
@testable import KeepAwakeCore

final class WakePolicyTests: XCTestCase {
    func testDefaultPolicyStaysAwakeForThirtyMinutes() {
        let policy = WakePolicy()
        XCTAssertTrue(policy.stayAwakeOnSystemWake)
        XCTAssertEqual(policy.onWakeDuration, .minutes(30))
        XCTAssertEqual(
            policy.commandOnSystemWake(sessionIsActive: false),
            .on(.minutes(30))
        )
    }

    func testActiveSessionIsNotReplacedOnWake() {
        let policy = WakePolicy()
        XCTAssertNil(policy.commandOnSystemWake(sessionIsActive: true))
    }

    func testDisabledPolicyReturnsNil() {
        let policy = WakePolicy(stayAwakeOnSystemWake: false)
        XCTAssertNil(policy.commandOnSystemWake(sessionIsActive: false))
    }
}

final class AppDefaultsTests: XCTestCase {
    func testLaunchUsesUntilTurnedOff() {
        XCTAssertEqual(AppDefaults.durationOnLaunch, .indefinite)
        XCTAssertEqual(AppDefaults.durationOnLaunch.title, "Until turned off")
    }

    func testLaunchWakePolicyMatchesDefault() {
        XCTAssertEqual(AppDefaults.wakePolicy, WakePolicy())
    }
}