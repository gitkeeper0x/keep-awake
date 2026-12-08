import XCTest
@testable import KeepAwakeCore

final class FakeLaunchAtLogin: LaunchAtLoginControlling {
    var isEnabled = false
    var errorToThrow: Error?
    private(set) var setCalls: [Bool] = []

    func setEnabled(_ enabled: Bool) throws {
        setCalls.append(enabled)
        if let errorToThrow { throw errorToThrow }
        isEnabled = enabled
    }
}

enum FakeLaunchError: Error {
    case denied
}

final class LaunchAtLoginControllerTests: XCTestCase {
    func testStartsFromBackingStore() {
        let fake = FakeLaunchAtLogin()
        fake.isEnabled = true
        let controller = LaunchAtLoginController(store: fake)

        XCTAssertTrue(controller.isEnabled)
        XCTAssertNil(controller.errorMessage)
    }

    func testEnablePersistsThroughStore() throws {
        let fake = FakeLaunchAtLogin()
        let controller = LaunchAtLoginController(store: fake)

        controller.setEnabled(true)

        XCTAssertEqual(fake.setCalls, [true])
        XCTAssertTrue(controller.isEnabled)
        XCTAssertNil(controller.errorMessage)
    }

    func testDisablePersistsThroughStore() {
        let fake = FakeLaunchAtLogin()
        fake.isEnabled = true
        let controller = LaunchAtLoginController(store: fake)

        controller.setEnabled(false)

        XCTAssertEqual(fake.setCalls, [false])
        XCTAssertFalse(controller.isEnabled)
    }

    func testFailureKeepsPreviousStateAndSurfacesError() {
        let fake = FakeLaunchAtLogin()
        fake.isEnabled = false
        fake.errorToThrow = FakeLaunchError.denied
        let controller = LaunchAtLoginController(store: fake)

        controller.setEnabled(true)

        XCTAssertFalse(controller.isEnabled)
        XCTAssertNotNil(controller.errorMessage)
        XCTAssertEqual(fake.setCalls, [true])
    }
}
