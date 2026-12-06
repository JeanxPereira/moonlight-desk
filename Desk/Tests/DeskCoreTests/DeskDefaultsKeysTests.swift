import XCTest
@testable import DeskCore

final class DeskDefaultsKeysTests: XCTestCase {
    func testKeysArePrefixed() {
        let keys = [
            DeskDefaultsKeys.glass, DeskDefaultsKeys.mode, DeskDefaultsKeys.hostLayout,
            DeskDefaultsKeys.handleX, DeskDefaultsKeys.handleY,
        ]
        for k in keys {
            XCTAssertTrue(k.hasPrefix("desk."), k)
        }
        XCTAssertEqual(Set(keys).count, keys.count)
    }
}
