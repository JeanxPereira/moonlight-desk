import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// Geometry of a zoomed stream inside its scroll view.
public enum ZoomMath {
    /// Visible part of the content, as a fraction of it. Content with no size counts as fully visible.
    public static func viewport(contentSize: CGSize, offset: CGPoint, boundsSize: CGSize) -> CGRect {
        guard contentSize.width > 0, contentSize.height > 0 else {
            return CGRect(x: 0, y: 0, width: 1, height: 1)
        }
        let width: CGFloat = min(boundsSize.width / contentSize.width, 1)
        let height: CGFloat = min(boundsSize.height / contentSize.height, 1)
        return CGRect(
            x: offset.x / contentSize.width, y: offset.y / contentSize.height,
            width: width, height: height)
    }

    /// Offset that centres the view on `p`, a point of the content in 0...1, kept in range.
    public static func offset(centeringOn p: CGPoint, contentSize: CGSize, boundsSize: CGSize, bottomInset: CGFloat) -> CGPoint {
        clampedOffset(
            CGPoint(
                x: p.x * contentSize.width - boundsSize.width / 2,
                y: p.y * contentSize.height - boundsSize.height / 2),
            contentSize: contentSize, boundsSize: boundsSize, bottomInset: bottomInset)
    }

    /// Keeps `o` inside the content. `bottomInset` allows scrolling that much past the bottom.
    public static func clampedOffset(_ o: CGPoint, contentSize: CGSize, boundsSize: CGSize, bottomInset: CGFloat) -> CGPoint {
        let maxX = max(contentSize.width - boundsSize.width, 0)
        let maxY = max(contentSize.height - boundsSize.height, 0) + max(bottomInset, 0)
        return CGPoint(x: min(max(o.x, 0), maxX), y: min(max(o.y, 0), maxY))
    }
}
