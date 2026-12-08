import XCTest
@testable import KeepAwakeCore

final class WakeRequestParserTests: XCTestCase {
    func testOnWithoutMinutesIsIndefinite() throws {
        let url = try XCTUnwrap(URL(string: "keepawake://on"))
        XCTAssertEqual(WakeRequestParser.parse(url: url), .on(.indefinite))
    }

    func testOnWithMinutes() throws {
        let url = try XCTUnwrap(URL(string: "keepawake://on?minutes=60"))
        XCTAssertEqual(WakeRequestParser.parse(url: url), .on(.minutes(60)))
    }

    func testOff() throws {
        let url = try XCTUnwrap(URL(string: "keepawake://off"))
        XCTAssertEqual(WakeRequestParser.parse(url: url), .off)
    }

    func testInvalidHostIgnored() throws {
        let url = try XCTUnwrap(URL(string: "keepawake://nope"))
        XCTAssertNil(WakeRequestParser.parse(url: url))
    }

    func testWrongSchemeIgnored() throws {
        let url = try XCTUnwrap(URL(string: "https://example.com/on"))
        XCTAssertNil(WakeRequestParser.parse(url: url))
    }

    func testCLIOn() {
        XCTAssertEqual(WakeRequestParser.parse(arguments: ["on"]), .on(.indefinite))
    }

    func testCLIOnMinutes() {
        XCTAssertEqual(WakeRequestParser.parse(arguments: ["on", "30"]), .on(.minutes(30)))
    }

    func testCLIOff() {
        XCTAssertEqual(WakeRequestParser.parse(arguments: ["off"]), .off)
    }

    func testCLIInvalid() {
        XCTAssertNil(WakeRequestParser.parse(arguments: ["maybe"]))
        XCTAssertNil(WakeRequestParser.parse(arguments: ["on", "nope"]))
        XCTAssertNil(WakeRequestParser.parse(arguments: []))
    }

    func testDistributedPayload() {
        XCTAssertEqual(WakeRequestParser.parse(action: "on", minutes: nil), .on(.indefinite))
        XCTAssertEqual(WakeRequestParser.parse(action: "on", minutes: "30"), .on(.minutes(30)))
        XCTAssertEqual(WakeRequestParser.parse(action: "off", minutes: nil), .off)
        XCTAssertNil(WakeRequestParser.parse(action: "nope", minutes: nil))
    }
}
