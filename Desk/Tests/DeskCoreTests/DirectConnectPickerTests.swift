import XCTest
@testable import DeskCore

final class DirectConnectPickerTests: XCTestCase {
    private let apps = [
        (id: "2", name: "Steam Big Picture"), (id: "1", name: "Desktop"), (id: "3", name: "apollo"),
    ]

    func testResumesRunningApp() {
        XCTAssertEqual(DirectConnectPicker.pick(apps: apps, currentGame: "2"), "2")
    }

    func testNothingRunningPicksDesktop() {
        XCTAssertEqual(DirectConnectPicker.pick(apps: apps, currentGame: "0"), "1")
        XCTAssertEqual(DirectConnectPicker.pick(apps: apps, currentGame: nil), "1")
    }

    func testDesktopIsCaseInsensitive() {
        XCTAssertEqual(DirectConnectPicker.pick(apps: [(id: "9", name: "desktop")], currentGame: ""), "9")
    }

    func testNoDesktopPicksFirstAlphabetically() {
        XCTAssertEqual(
            DirectConnectPicker.pick(apps: [(id: "2", name: "Steam"), (id: "3", name: "apollo")], currentGame: "0"),
            "3")
    }

    func testRunningAppMissingFromListFallsBack() {
        XCTAssertEqual(DirectConnectPicker.pick(apps: apps, currentGame: "77"), "1")
    }

    func testEmptyListIsNil() {
        XCTAssertNil(DirectConnectPicker.pick(apps: [], currentGame: "0"))
    }

    func testHostQuery() {
        XCTAssertEqual(DirectConnectPicker.hostQuery(fromURLString: "moonlightdesk://connect?host=Ryzen"), "Ryzen")
        XCTAssertEqual(DirectConnectPicker.hostQuery(fromURLString: "moonlightdesk://connect?host=Meu%20PC"), "Meu PC")
        XCTAssertEqual(DirectConnectPicker.hostQuery(fromURLString: "MoonlightDesk://Connect?host=Ryzen"), "Ryzen")
    }

    func testHostQueryRejectsOtherURLs() {
        XCTAssertNil(DirectConnectPicker.hostQuery(fromURLString: "moonlightdesk://connect"))
        XCTAssertNil(DirectConnectPicker.hostQuery(fromURLString: "moonlightdesk://outra?host=x"))
        XCTAssertNil(DirectConnectPicker.hostQuery(fromURLString: "https://x/connect?host=y"))
        XCTAssertNil(DirectConnectPicker.hostQuery(fromURLString: "moonlightdesk://connect?host="))
        XCTAssertNil(DirectConnectPicker.hostQuery(fromURLString: ""))
    }
}
