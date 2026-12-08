import XCTest
@testable import KeepAwakeCore

final class AwakeDurationTests: XCTestCase {
    func testPresetsMatchSpec() {
        XCTAssertEqual(
            AwakeDuration.presets,
            [
                .indefinite,
                .minutes(15),
                .minutes(30),
                .minutes(60),
                .minutes(120),
                .minutes(240),
            ]
        )
    }

    func testTitles() {
        XCTAssertEqual(AwakeDuration.indefinite.title, "Until turned off")
        XCTAssertEqual(AwakeDuration.minutes(15).title, "15 minutes")
        XCTAssertEqual(AwakeDuration.minutes(60).title, "1 hour")
        XCTAssertEqual(AwakeDuration.minutes(120).title, "2 hours")
    }

    func testTimeInterval() {
        XCTAssertNil(AwakeDuration.indefinite.timeInterval)
        XCTAssertEqual(AwakeDuration.minutes(30).timeInterval, 30 * 60)
    }

    func testStableIdentifiers() {
        XCTAssertEqual(AwakeDuration.indefinite.id, "indefinite")
        XCTAssertEqual(AwakeDuration.minutes(15).id, "minutes-15")
    }
}
