import XCTest
@testable import KeepAwakeCore

final class WakeCommandFileTests: XCTestCase {
    func testRoundTripOnMinutes() throws {
        let data = try WakeCommandFile.encode(.on(.minutes(1)))
        XCTAssertEqual(WakeCommandFile.parse(data: data), .on(.minutes(1)))
    }

    func testRoundTripIndefinite() throws {
        let data = try WakeCommandFile.encode(.on(.indefinite))
        XCTAssertEqual(WakeCommandFile.parse(data: data), .on(.indefinite))
    }

    func testRoundTripOff() throws {
        let data = try WakeCommandFile.encode(.off)
        XCTAssertEqual(WakeCommandFile.parse(data: data), .off)
    }

    func testInvalidJSONReturnsNil() {
        XCTAssertNil(WakeCommandFile.parse(data: Data("{".utf8)))
    }
}
