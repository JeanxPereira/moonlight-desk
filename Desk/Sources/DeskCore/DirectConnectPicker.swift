import Foundation

/// Decisions behind connecting to a host without going through its app list.
public enum DirectConnectPicker {
    /// Id of the app to stream: the one already running on the host, else
    /// "Desktop", else the first by name. `nil` when the host has no apps.
    public static func pick(apps: [(id: String, name: String)], currentGame: String?) -> String? {
        if let running = currentGame, !running.isEmpty, running != "0",
           apps.contains(where: { $0.id == running }) {
            return running
        }
        if let desktop = apps.first(where: { $0.name.lowercased() == "desktop" }) {
            return desktop.id
        }
        return apps.min { $0.name.lowercased() < $1.name.lowercased() }?.id
    }

    /// Host named by a `moonlightdesk://connect?host=NAME` URL, or `nil` for any other URL.
    public static func hostQuery(fromURLString s: String) -> String? {
        guard let components = URLComponents(string: s),
              components.scheme?.lowercased() == "moonlightdesk",
              components.host?.lowercased() == "connect",
              let value = components.queryItems?.first(where: { $0.name == "host" })?.value else {
            return nil
        }
        let host = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return host.isEmpty ? nil : host
    }
}
