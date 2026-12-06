import Foundation
import XCTest
@testable import DeskCore

final class ZoomMathTests: XCTestCase {
    // 2x zoom on an iPhone 16 Pro in landscape.
    private let content = CGSize(width: 1748, height: 804)
    private let bounds = CGSize(width: 874, height: 402)

    func testViewportAtOrigin() {
        XCTAssertEqual(
            ZoomMath.viewport(contentSize: content, offset: .zero, boundsSize: bounds),
            CGRect(x: 0, y: 0, width: 0.5, height: 0.5))
    }

    func testViewportNoZoomIsWhole() {
        XCTAssertEqual(
            ZoomMath.viewport(contentSize: bounds, offset: .zero, boundsSize: bounds),
            CGRect(x: 0, y: 0, width: 1, height: 1))
    }

    func testViewportOfEmptyContentIsWhole() {
        XCTAssertEqual(
            ZoomMath.viewport(contentSize: .zero, offset: .zero, boundsSize: bounds),
            CGRect(x: 0, y: 0, width: 1, height: 1))
    }

    func testCenteringOnMiddle() {
        XCTAssertEqual(
            ZoomMath.offset(centeringOn: CGPoint(x: 0.5, y: 0.5), contentSize: content, boundsSize: bounds, bottomInset: 0),
            CGPoint(x: 437, y: 201))
    }

    func testCenteringOnCornerIsClamped() {
        XCTAssertEqual(
            ZoomMath.offset(centeringOn: CGPoint(x: 1, y: 1), contentSize: content, boundsSize: bounds, bottomInset: 0),
            CGPoint(x: 874, y: 402))
    }

    func testBottomInsetAllowsExtraScroll() {
        XCTAssertEqual(
            ZoomMath.clampedOffset(CGPoint(x: 0, y: 9999), contentSize: content, boundsSize: bounds, bottomInset: 200),
            CGPoint(x: 0, y: 602))
    }

    func testInsetWorksWithoutZoom() {
        XCTAssertEqual(
            ZoomMath.clampedOffset(CGPoint(x: 50, y: 150), contentSize: bounds, boundsSize: bounds, bottomInset: 200),
            CGPoint(x: 0, y: 150))
    }

    func testRemovingInsetPullsBackInBounds() {
        XCTAssertEqual(
            ZoomMath.clampedOffset(CGPoint(x: 0, y: 602), contentSize: content, boundsSize: bounds, bottomInset: 0),
            CGPoint(x: 0, y: 402))
    }

    func testNegativeOffsetClampsToZero() {
        XCTAssertEqual(
            ZoomMath.clampedOffset(CGPoint(x: -30, y: -5), contentSize: content, boundsSize: bounds, bottomInset: 0),
            .zero)
    }
}
