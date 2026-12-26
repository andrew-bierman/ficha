import AppIntents
import FormaCore

/// Represents a saved Forma widget document selectable in WidgetKit configuration.
struct FormaWidgetEntity: AppEntity, Identifiable, Hashable {
    static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "Forma Widget")
    static var defaultQuery = FormaWidgetQuery()

    var id: UUID
    var name: String
    var family: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)", subtitle: "\(family.capitalized)")
    }

    init(document: WidgetDocument) {
        self.id = document.id
        self.name = document.name
        self.family = document.family.displayName
    }
}

struct FormaWidgetQuery: EntityQuery {
    func entities(for identifiers: [UUID]) async throws -> [FormaWidgetEntity] {
        await MainActor.run {
            let store = FormaStore()
            return store.documents
                .filter { identifiers.contains($0.id) }
                .map(FormaWidgetEntity.init(document:))
        }
    }

    func suggestedEntities() async throws -> [FormaWidgetEntity] {
        await MainActor.run {
            let store = FormaStore()
            return store.documents.map(FormaWidgetEntity.init(document:))
        }
    }

    func defaultResult() async -> FormaWidgetEntity? {
        await MainActor.run {
            let store = FormaStore()
            return store.documents.first.map(FormaWidgetEntity.init(document:))
        }
    }
}

struct SelectFormaWidgetIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Select Forma Widget"
    static var description = IntentDescription("Choose any saved Forma widget to display.")

    @Parameter(title: "Widget")
    var widget: FormaWidgetEntity?

    init() {}

    init(widget: FormaWidgetEntity?) {
        self.widget = widget
    }
}
