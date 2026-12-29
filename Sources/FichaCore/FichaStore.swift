import Foundation
import Observation

/// Persists `WidgetDocument` specs in the shared App Group container (with `UserDefaults.standard` fallback)
/// and provides JSON import/export helpers.
@MainActor
@Observable
public final class FichaStore {
    nonisolated public static let appGroupID = "group.com.biermancollective.ficha.shared"
    nonisolated static let storageKey = "ficha.widget.documents.v1"
    nonisolated static let corruptBackupKey = "ficha.widget.documents.v1.corrupt"

    private static let isoDecoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    private static let isoEncoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()

    private static let prettyEncoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()

    /// `true` when the App Group container is reachable, i.e. the app and widget extension really share
    /// storage. When `false` (missing entitlement, unsigned build) each process falls back to its own defaults
    /// and widgets will not see documents saved in the app.
    nonisolated public static var isAppGroupAvailable: Bool {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID) != nil
    }

    public private(set) var documents: [WidgetDocument] = []
    @ObservationIgnored private var documentsByID: [UUID: WidgetDocument] = [:]

    private let defaults: UserDefaults
    private let validator = FichaValidator()

    /// - Parameters:
    ///   - defaults: Backing store; defaults to the App Group suite, falling back to `.standard`.
    ///   - seedPresets: Seed starter presets on first launch. Pass `false` from read-only callers such as the
    ///     widget extension so it never writes to shared storage (and cannot race the app's first-launch seed).
    public init(defaults: UserDefaults? = nil, seedPresets: Bool = true) {
        if let defaults {
            self.defaults = defaults
        } else if let groupDefaults = UserDefaults(suiteName: Self.appGroupID) {
            self.defaults = groupDefaults
        } else {
            self.defaults = .standard
        }
        _ = loadDocuments()
        if seedPresets {
            seedPresetsIfNeeded()
        }
    }

    /// Loads all saved widget documents from persistence.
    @discardableResult
    public func loadDocuments() -> [WidgetDocument] {
        guard let data = defaults.data(forKey: Self.storageKey) else {
            applyDocuments([])
            return []
        }
        guard let entries = try? Self.isoDecoder.decode([LossyDocument].self, from: data) else {
            // Unreadable blob: keep a copy for recovery before anything can overwrite it.
            if defaults.data(forKey: Self.corruptBackupKey) == nil {
                defaults.set(data, forKey: Self.corruptBackupKey)
            }
            applyDocuments([])
            return []
        }
        // One bad document must not discard every other saved widget.
        let decoded = entries.compactMap(\.document)
        applyDocuments(decoded)
        return decoded
    }

    /// Saves the provided list of widget documents to persistence.
    /// Returns `false` if encoding failed (the previous persisted value is left untouched).
    @discardableResult
    public func saveDocuments(_ newDocuments: [WidgetDocument]) -> Bool {
        guard let data = try? Self.isoEncoder.encode(newDocuments) else { return false }
        applyDocuments(newDocuments)
        defaults.set(data, forKey: Self.storageKey)
        return true
    }

    /// Inserts or updates a widget document by `id`.
    public func upsert(_ document: WidgetDocument) {
        var updated = documents
        var stamped = document
        stamped.updatedAt = Date()
        if documentsByID[stamped.id] != nil,
           let index = updated.firstIndex(where: { $0.id == stamped.id }) {
            updated[index] = stamped
        } else {
            updated.insert(stamped, at: 0)
        }
        saveDocuments(updated)
    }

    /// Deletes a widget document by `id`.
    public func delete(id: UUID) {
        guard documentsByID[id] != nil else { return }
        let updated = documents.filter { $0.id != id }
        saveDocuments(updated)
    }

    /// Finds a widget document by `id` in O(1) time.
    public func document(id: UUID) -> WidgetDocument? {
        documentsByID[id]
    }

    /// Seeds the starter presets on first launch only (when nothing has ever been persisted).
    /// A user who deletes every widget, or whose stored data is unreadable, is never silently re-seeded
    /// over their data; use `restorePresets()` to bring presets back explicitly.
    public func seedPresetsIfNeeded() {
        guard defaults.object(forKey: Self.storageKey) == nil else { return }
        saveDocuments(FichaPresets.all)
    }

    /// Resets/restores any missing starter presets without deleting user widgets.
    public func restorePresets() {
        let missing = FichaPresets.all.filter { documentsByID[$0.id] == nil }
        guard !missing.isEmpty else { return }
        var updated = documents
        updated.append(contentsOf: missing)
        saveDocuments(updated)
    }

    /// Exports a `WidgetDocument` as formatted JSON.
    public func exportJSON(_ document: WidgetDocument) throws -> String {
        let data = try Self.prettyEncoder.encode(document)
        return String(decoding: data, as: UTF8.self)
    }

    /// Validates and imports a `WidgetDocument` from JSON.
    public func importJSON(_ json: String) throws -> WidgetDocument {
        switch validator.validateJSON(json) {
        case .success(let document):
            upsert(document)
            return document
        case .failure(let failure):
            throw failure.errors.first ?? FichaValidationError.invalidJSON("Unknown validation error")
        }
    }

    private func applyDocuments(_ newDocuments: [WidgetDocument]) {
        documents = newDocuments
        var index: [UUID: WidgetDocument] = [:]
        index.reserveCapacity(newDocuments.count)
        for doc in newDocuments {
            index[doc.id] = doc
        }
        documentsByID = index
    }

    /// Decodes one array element, yielding `nil` instead of throwing when it is malformed.
    private struct LossyDocument: Decodable {
        let document: WidgetDocument?
        init(from decoder: Decoder) throws {
            document = try? WidgetDocument(from: decoder)
        }
    }
}
