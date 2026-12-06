#if canImport(UIKit)
import DeskCore
import UIKit

@objc public final class DeskOverlay: NSObject {
    @objc public static func ping() -> String {
        "DeskCore \(DeskCore.version)"
    }
}
#endif
