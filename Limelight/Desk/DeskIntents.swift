import AppIntents
import Foundation

/// A saved PC, as the Shortcuts app and Siri see it.
struct HostEntity: AppEntity {
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "PC"
    static var defaultQuery = HostQuery()

    /// The host's UUID.
    let id: String
    let name: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)")
    }
}

struct HostQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [HostEntity] {
        allHosts().filter { identifiers.contains($0.id) }
    }

    func suggestedEntities() async throws -> [HostEntity] {
        allHosts()
    }

    private func allHosts() -> [HostEntity] {
        DeskHosts.savedHosts().compactMap { host in
            guard let id = host["uuid"], let name = host["name"] else { return nil }
            return HostEntity(id: id, name: name)
        }
    }
}

struct ConnectHostIntent: AppIntent {
    static var title: LocalizedStringResource = "Conectar ao PC"
    static var description = IntentDescription("Abre o app e entra direto na tela do PC escolhido.")
    static var openAppWhenRun = true

    @Parameter(title: "PC")
    var host: HostEntity

    @MainActor
    func perform() async throws -> some IntentResult {
        DeskHosts.requestDirectConnect(toUuid: host.id)
        return .result()
    }
}

struct DeskShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: ConnectHostIntent(),
            phrases: [
                "Conectar ao \(\.$host) no \(.applicationName)",
                "Abrir \(\.$host) no \(.applicationName)",
            ],
            shortTitle: "Conectar ao PC",
            systemImageName: "desktopcomputer")
    }
}

/// Lets Objective-C tell the system that the list of PCs changed.
@objc final class DeskIntentsBridge: NSObject {
    @objc static func refresh() {
        DeskShortcuts.updateAppShortcutParameters()
    }
}
