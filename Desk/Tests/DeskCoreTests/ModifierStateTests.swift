import XCTest
@testable import DeskCore

final class ModifierStateTests: XCTestCase {
    func testStartsOff() {
        let s = ModifierState()
        for m in Modifier.allCases {
            XCTAssertEqual(s.phase(m), .off)
            XCTAssertFalse(s.isActive(m))
        }
    }

    func testTapOnceIsOneShot() {
        var s = ModifierState()
        s.tap(.ctrl, at: 0)
        XCTAssertEqual(s.phase(.ctrl), .oneShot)
        XCTAssertTrue(s.isActive(.ctrl))
    }

    func testDoubleTapWithinWindowLocks() {
        var s = ModifierState()
        s.tap(.ctrl, at: 0)
        s.tap(.ctrl, at: 0.3)
        XCTAssertEqual(s.phase(.ctrl), .locked)
        XCTAssertTrue(s.isActive(.ctrl))
    }

    func testSecondTapAfterWindowTurnsOff() {
        var s = ModifierState()
        s.tap(.ctrl, at: 0)
        s.tap(.ctrl, at: 0.5)
        XCTAssertEqual(s.phase(.ctrl), .off)
    }

    func testTapWhenLockedTurnsOff() {
        var s = ModifierState()
        s.tap(.alt, at: 0)
        s.tap(.alt, at: 0.1)
        s.tap(.alt, at: 5)
        XCTAssertEqual(s.phase(.alt), .off)
    }

    func testConsumeClearsOneShotKeepsLocked() {
        var s = ModifierState()
        s.tap(.ctrl, at: 0)
        s.tap(.shift, at: 1)
        s.tap(.shift, at: 1.1)
        s.consumeOneShots()
        XCTAssertEqual(s.phase(.ctrl), .off)
        XCTAssertEqual(s.phase(.shift), .locked)
    }

    func testTapAfterConsumeStartsFresh() {
        var s = ModifierState()
        s.tap(.ctrl, at: 0)
        s.consumeOneShots()
        s.tap(.ctrl, at: 0.1)
        XCTAssertEqual(s.phase(.ctrl), .oneShot)
    }

    func testModifiersAreIndependent() {
        var s = ModifierState()
        s.tap(.ctrl, at: 0)
        s.tap(.alt, at: 0.1)
        XCTAssertEqual(s.phase(.ctrl), .oneShot)
        XCTAssertEqual(s.phase(.alt), .oneShot)
    }
}
