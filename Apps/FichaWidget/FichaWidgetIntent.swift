import AppIntents
import FichaCore

/// Represents a saved Ficha widget document selectable in WidgetKit configuration.
struct FichaWidgetEntity: AppEntity, Identifiable, Hashable {
    static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "Ficha Widget")
    static var defaultQuery = FichaWidgetQuery()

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

struct FichaWidgetQuery: EntityQuery {
    func entities(for identifiers: [UUID]) async throws -> [FichaWidgetEntity] {
        await MainActor.run {
            let store = FichaStore(seedPresets: false)
            return store.documents
                .filter { identifiers.contains($0.id) }
                .map(FichaWidgetEntity.init(document:))
        }
    }

    func suggestedEntities() async throws -> [FichaWidgetEntity] {
        await MainActor.run {
            let store = FichaStore(seedPresets: false)
            return store.documents.map(FichaWidgetEntity.init(document:))
        }
    }

    func defaultResult() async -> FichaWidgetEntity? {
        await MainActor.run {
            let store = FichaStore(seedPresets: false)
            return store.documents.first.map(FichaWidgetEntity.init(document:))
        }
    }
}

struct SelectFichaWidgetIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Select Ficha Widget"
    static var description = IntentDescription("Choose any saved Ficha widget to display.")

    @Parameter(title: "Widget")
    var widget: FichaWidgetEntity?

    init() {}

    init(widget: FichaWidgetEntity?) {
        self.widget = widget
    }
}
