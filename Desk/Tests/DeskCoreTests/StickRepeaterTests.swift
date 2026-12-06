import XCTest
@testable import DeskCore

final class StickRepeaterTests: XCTestCase {
    func testCenterIsNil() {
        XCTAssertNil(StickRepeater.sample(dx: 0, dy: 0))
    }

    func testDeadZone() {
        XCTAssertNil(StickRepeater.sample(dx: 0.2, dy: 0.1))
    }

    func testSlowRight() {
        let s = StickRepeater.sample(dx: 0.5, dy: 0.1)
        XCTAssertEqual(s?.direction, .right)
        XCTAssertEqual(s?.interval ?? 0, 0.200, accuracy: 0.001)
    }

    func testFastUp() {
        let s = StickRepeater.sample(dx: 0.1, dy: -0.9)
        XCTAssertEqual(s?.direction, .up)
        XCTAssertEqual(s?.interval ?? 0, 0.070, accuracy: 0.001)
    }

    func testDownIsPositiveY() {
        XCTAssertEqual(StickRepeater.sample(dx: 0, dy: 0.6)?.direction, .down)
    }

    func testBeyondEdgeIsClampedAndFast() {
        let s = StickRepeater.sample(dx: -3, dy: 0)
        XCTAssertEqual(s?.direction, .left)
        XCTAssertEqual(s?.interval ?? 0, 0.070, accuracy: 0.001)
    }

    func testThresholdIsSlow() {
        XCTAssertEqual(StickRepeater.sample(dx: 0.75, dy: 0)?.interval ?? 0, 0.200, accuracy: 0.001)
    }

    func testFnMapsToNavigation() {
        XCTAssertEqual(StickRepeater.key(for: .left, fn: true), .home)
        XCTAssertEqual(StickRepeater.key(for: .right, fn: true), .end)
        XCTAssertEqual(StickRepeater.key(for: .up, fn: true), .pageUp)
        XCTAssertEqual(StickRepeater.key(for: .down, fn: true), .pageDown)
    }

    func testArrowsWithoutFn() {
        XCTAssertEqual(StickRepeater.key(for: .left, fn: false), .left)
        XCTAssertEqual(StickRepeater.key(for: .right, fn: false), .right)
        XCTAssertEqual(StickRepeater.key(for: .up, fn: false), .up)
        XCTAssertEqual(StickRepeater.key(for: .down, fn: false), .down)
    }
}
