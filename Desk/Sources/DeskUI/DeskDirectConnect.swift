#if canImport(UIKit)
import DeskCore
import Foundation

/// Objective-C entry points for connecting straight to a host.
@objc public final class DeskDirectConnect: NSObject {
    /// Posted when a direct connection was requested while the app is running.
    @objc public static let requestedNotification = "DeskDirectConnectRequested"

    /// `ids` and `names` describe the host's apps, index by index.
    @objc(pickAppIdWithIds:names:currentGame:)
    public static func pickAppId(ids: [String], names: [String], currentGame: String?) -> String? {
        let apps = zip(ids, names).map { (id: $0, name: $1) }
        return DirectConnectPicker.pick(apps: apps, currentGame: currentGame)
    }

    @objc(hostQueryFromURL:)
    public static func hostQuery(from url: URL) -> String? {
        DirectConnectPicker.hostQuery(fromURLString: url.absoluteString)
    }
}
#endif
