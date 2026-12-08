import XCTest
@testable import KeepAwakeCore

final class FakeSleepAssertion: SleepAssertionControlling {
    private(set) var acquireCount = 0
    private(set) var releaseCount = 0
    private(set) var lastReason: String?
    var nextToken: AssertionToken = AssertionToken(id: 1)
    var errorToThrow: Error?

    func acquire(reason: String) throws -> AssertionToken {
        if let errorToThrow { throw errorToThrow }
        acquireCount += 1
        lastReason = reason
        return nextToken
    }

    func release(_ token: AssertionToken) {
        releaseCount += 1
        _ = token
    }
}

enum FakeAssertionError: Error {
    case boom
}

final class AwakeSessionTests: XCTestCase {
    func testStartsOff() {
        let session = AwakeSession(assertion: FakeSleepAssertion(), now: { Date(timeIntervalSince1970: 0) })
        XCTAssertFalse(session.isActive)
        XCTAssertNil(session.activeDuration)
        XCTAssertNil(session.endsAt)
        XCTAssertNil(session.errorMessage)
        XCTAssertEqual(session.statusText, "Off — Mac can sleep normally")
    }

    func testActivateIndefiniteAcquiresAssertion() throws {
        let fake = FakeSleepAssertion()
        let session = AwakeSession(assertion: fake, now: { Date(timeIntervalSince1970: 100) })

        session.activate(.indefinite)

        XCTAssertTrue(session.isActive)
        XCTAssertEqual(session.activeDuration, .indefinite)
        XCTAssertNil(session.endsAt)
        XCTAssertEqual(fake.acquireCount, 1)
        XCTAssertEqual(session.statusText, "On — until you turn it off")
        XCTAssertNotNil(fake.lastReason)
    }

    func testActivateTimedSetsEndsAt() {
        let fake = FakeSleepAssertion()
        let start = Date(timeIntervalSince1970: 1_000)
        let session = AwakeSession(assertion: fake, now: { start })

        session.activate(.minutes(30))

        XCTAssertEqual(session.endsAt, start.addingTimeInterval(30 * 60))
        XCTAssertEqual(session.statusText, "On — sleeps in 30 minutes")
    }

    func testFormatRemaining() {
        XCTAssertEqual(AwakeSession.formatRemaining(60), "1 minute")
        XCTAssertEqual(AwakeSession.formatRemaining(120), "2 minutes")
        XCTAssertEqual(AwakeSession.formatRemaining(3600), "1 hour")
        XCTAssertEqual(AwakeSession.formatRemaining(3660), "1 hour 1 minute")
        XCTAssertEqual(AwakeSession.formatRemaining(10), "less than a minute")
    }

    func testDeactivateReleasesAssertion() {
        let fake = FakeSleepAssertion()
        let session = AwakeSession(assertion: fake, now: { Date(timeIntervalSince1970: 0) })
        session.activate(.indefinite)

        session.deactivate()

        XCTAssertFalse(session.isActive)
        XCTAssertEqual(fake.releaseCount, 1)
        XCTAssertEqual(session.statusText, "Off — Mac can sleep normally")
    }

    func testReactivateReleasesPreviousAssertion() {
        let fake = FakeSleepAssertion()
        fake.nextToken = AssertionToken(id: 7)
        let session = AwakeSession(assertion: fake, now: { Date(timeIntervalSince1970: 0) })
        session.activate(.indefinite)
        fake.nextToken = AssertionToken(id: 8)

        session.activate(.minutes(15))

        XCTAssertEqual(fake.releaseCount, 1)
        XCTAssertEqual(fake.acquireCount, 2)
        XCTAssertEqual(session.activeDuration, .minutes(15))
    }

    func testExpireIfNeededDeactivatesWhenPastEndsAt() {
        var now = Date(timeIntervalSince1970: 0)
        let fake = FakeSleepAssertion()
        let session = AwakeSession(assertion: fake, now: { now })
        session.activate(.minutes(15))

        now = Date(timeIntervalSince1970: 15 * 60)
        session.expireIfNeeded()

        XCTAssertFalse(session.isActive)
        XCTAssertEqual(fake.releaseCount, 1)
    }

    func testExpireIfNeededIgnoresIndefinite() {
        let fake = FakeSleepAssertion()
        let session = AwakeSession(assertion: fake, now: { Date(timeIntervalSince1970: 999_999) })
        session.activate(.indefinite)

        session.expireIfNeeded()

        XCTAssertTrue(session.isActive)
        XCTAssertEqual(fake.releaseCount, 0)
    }

    func testAcquireFailureLeavesSessionOffWithError() {
        let fake = FakeSleepAssertion()
        fake.errorToThrow = FakeAssertionError.boom
        let session = AwakeSession(assertion: fake, now: { Date(timeIntervalSince1970: 0) })

        session.activate(.indefinite)

        XCTAssertFalse(session.isActive)
        XCTAssertNotNil(session.errorMessage)
        XCTAssertEqual(fake.releaseCount, 0)
    }

    func testDeactivateClearsErrorByDefault() {
        let fake = FakeSleepAssertion()
        fake.errorToThrow = FakeAssertionError.boom
        let session = AwakeSession(assertion: fake, now: { Date(timeIntervalSince1970: 0) })
        session.activate(.indefinite)
        XCTAssertNotNil(session.errorMessage)

        session.deactivate()

        XCTAssertNil(session.errorMessage)
    }
}
