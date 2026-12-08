import XCTest
@testable import KeepAwakeCore

final class MenuChromeTests: XCTestCase {
    func testOnShowsSteamAndHidesRestoreWhileDockIconIsVisible() {
        let chrome = MenuChrome(sessionIsActive: true, dockIconVisible: true)
        XCTAssertTrue(chrome.showsSteam)
        XCTAssertFalse(chrome.showsDockRestore)
    }

    func testOffHidesSteam() {
        let chrome = MenuChrome(sessionIsActive: false, dockIconVisible: true)
        XCTAssertFalse(chrome.showsSteam)
        XCTAssertFalse(chrome.showsDockRestore)
    }

    func testClosedDockIconShowsRestoreWithoutTurningSteamOff() {
        let chrome = MenuChrome(sessionIsActive: true, dockIconVisible: false)
        XCTAssertTrue(chrome.showsSteam)
        XCTAssertTrue(chrome.showsDockRestore)
    }

    func testClosedDockIconAndOffSessionShowsRestoreWithoutSteam() {
        let chrome = MenuChrome(sessionIsActive: false, dockIconVisible: false)
        XCTAssertFalse(chrome.showsSteam)
        XCTAssertTrue(chrome.showsDockRestore)
    }
}
