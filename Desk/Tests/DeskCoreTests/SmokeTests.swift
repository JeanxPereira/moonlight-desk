import XCTest
@testable import DeskCore

final class SmokeTests: XCTestCase {
    func testVersion() {
        XCTAssertEqual(DeskCore.version, "1")
    }
}
