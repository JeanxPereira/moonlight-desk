#if canImport(UIKit)
import DeskCore
import UIKit

/// Desk preferences, stored in the standard `UserDefaults`.
@objc public final class DeskDefaults: NSObject {
    /// Posted on the main queue's notification center after every write.
    public static let didChange = Notification.Name("DeskDefaultsDidChange")

    private static var store: UserDefaults { .standard }

    private static func changed() {
        NotificationCenter.default.post(name: didChange, object: nil)
    }

    @objc public static var glassEnabled: Bool {
        get { store.object(forKey: DeskDefaultsKeys.glass) as? Bool ?? true }
        set {
            store.set(newValue, forKey: DeskDefaultsKeys.glass)
            changed()
        }
    }

    /// `"abnt2"` or `"us"`. Anything else reads back as `"abnt2"`.
    @objc public static var hostLayoutRaw: String {
        get { hostLayout.rawValue }
        set {
            store.set(newValue, forKey: DeskDefaultsKeys.hostLayout)
            changed()
        }
    }

    public static var hostLayout: HostLayout {
        store.string(forKey: DeskDefaultsKeys.hostLayout).flatMap(HostLayout.init(rawValue:)) ?? .abnt2
    }

    public static var keyboardMode: KeyboardMode {
        get { store.string(forKey: DeskDefaultsKeys.mode).flatMap(KeyboardMode.init(rawValue:)) ?? .full }
        set {
            store.set(newValue.rawValue, forKey: DeskDefaultsKeys.mode)
            changed()
        }
    }

    /// Where the handle was last dropped. `nil` means the default corner.
    public static var handlePosition: CGPoint? {
        get {
            guard let x = store.object(forKey: DeskDefaultsKeys.handleX) as? Double,
                  let y = store.object(forKey: DeskDefaultsKeys.handleY) as? Double else {
                return nil
            }
            return CGPoint(x: x, y: y)
        }
        set {
            if let p = newValue {
                store.set(Double(p.x), forKey: DeskDefaultsKeys.handleX)
                store.set(Double(p.y), forKey: DeskDefaultsKeys.handleY)
            } else {
                store.removeObject(forKey: DeskDefaultsKeys.handleX)
                store.removeObject(forKey: DeskDefaultsKeys.handleY)
            }
            changed()
        }
    }
}
#endif
