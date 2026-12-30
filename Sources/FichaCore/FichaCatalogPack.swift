import Foundation

/// Portable, versioned bundle of `WidgetDocument` specs and optional `WidgetTheme` definitions
/// (`.ficha-pack.json`) for sharing, backup, and preflight quality verification.
public struct FichaCatalogPack: Codable, Equatable, Sendable, Identifiable {
    public static let currentSchemaVersion = 1

    public var schemaVersion: Int
    public var id: UUID
    public var name: String
    public var summary: String?
    public var author: String?
    public var exportedAt: Date
    public var documents: [WidgetDocument]
    public var themes: [WidgetTheme]

    enum CodingKeys: String, CodingKey {
        case schemaVersion, id, name, summary, author, exportedAt, documents, themes
    }

    public init(
        schemaVersion: Int = Self.currentSchemaVersion,
        id: UUID = UUID(),
        name: String,
        summary: String? = nil,
        author: String? = nil,
        exportedAt: Date = Date(),
        documents: [WidgetDocument],
        themes: [WidgetTheme] = []
    ) {
        self.schemaVersion = schemaVersion
        self.id = id
        self.name = name
        self.summary = summary
        self.author = author
        self.exportedAt = exportedAt
        self.documents = documents
        self.themes = themes
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.schemaVersion = try container.decodeIfPresent(Int.self, forKey: .schemaVersion) ?? Self.currentSchemaVersion
        self.id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        self.name = try container.decode(String.self, forKey: .name)
        self.summary = try container.decodeIfPresent(String.self, forKey: .summary)
        self.author = try container.decodeIfPresent(String.self, forKey: .author)
        self.exportedAt = try container.decodeIfPresent(Date.self, forKey: .exportedAt) ?? Date()
        self.documents = try container.decodeIfPresent([WidgetDocument].self, forKey: .documents) ?? []
        self.themes = try container.decodeIfPresent([WidgetTheme].self, forKey: .themes) ?? []
    }
}

/// Validation and serialization errors emitted by `FichaCatalogPackCodec`.
public enum FichaCatalogPackError: Error, LocalizedError, Equatable, Sendable {
    case unsupportedSchemaVersion(found: Int, maxSupported: Int)
    case emptyPackName
    case emptyPack
    case packTooLarge(bytes: Int, limit: Int)
    case tooManyDocuments(count: Int, limit: Int)
    case tooManyThemes(count: Int, limit: Int)
    case duplicateDocumentID(UUID)
    case duplicateThemeID(UUID)
    case invalidJSON(String)
    case invalidDocument(documentID: UUID, documentName: String, errors: [FichaValidationError])
    case invalidTheme(themeID: UUID, themeName: String, errors: [FichaValidationError])

    public var errorDescription: String? {
        switch self {
        case .unsupportedSchemaVersion(let found, let maxSupported):
            return "Unsupported pack schemaVersion \(found) (supported: 1...\(maxSupported))."
        case .emptyPackName:
            return "Catalog pack name cannot be empty."
        case .emptyPack:
            return "Catalog pack must contain at least one widget document or theme."
        case .packTooLarge(let bytes, let limit):
            return "Catalog pack JSON is \(bytes) bytes; the maximum is \(limit) bytes."
        case .tooManyDocuments(let count, let limit):
            return "Catalog pack contains \(count) documents; the maximum is \(limit)."
        case .tooManyThemes(let count, let limit):
            return "Catalog pack contains \(count) themes; the maximum is \(limit)."
        case .duplicateDocumentID(let id):
            return "Catalog pack contains duplicate document ID \(id.uuidString)."
        case .duplicateThemeID(let id):
            return "Catalog pack contains duplicate theme ID \(id.uuidString)."
        case .invalidJSON(let detail):
            return "Invalid catalog pack JSON: \(detail)"
        case .invalidDocument(_, let name, let errors):
            let detail = errors.compactMap(\.errorDescription).joined(separator: "; ")
            return "Invalid document '\(name)': \(detail)"
        case .invalidTheme(_, let name, let errors):
            let detail = errors.compactMap(\.errorDescription).joined(separator: "; ")
            return "Invalid theme '\(name)': \(detail)"
        }
    }
}

/// Preflight sizing, WCAG contrast, and WidgetKit capability report for a `FichaCatalogPack`.
public struct FichaCatalogPackPreflight: Codable, Equatable, Sendable {
    public let packName: String
    public let documentCount: Int
    public let themeCount: Int
    public let layoutReport: FichaLayoutAuditReport
    public let contrastReport: FichaThemeContrastReport
    public let liquidGlassDocumentCount: Int
    public let multiFamilyDocumentCount: Int
    public let interactiveDocumentCount: Int

    /// `true` when every widget in the pack passes `FichaLayoutAuditor` with zero errors and zero warnings.
    public var isProductionReady: Bool {
        layoutReport.errorCount == 0 && layoutReport.warningCount == 0
    }

    public init(
        packName: String,
        documentCount: Int,
        themeCount: Int,
        layoutReport: FichaLayoutAuditReport,
        contrastReport: FichaThemeContrastReport,
        liquidGlassDocumentCount: Int,
        multiFamilyDocumentCount: Int,
        interactiveDocumentCount: Int
    ) {
        self.packName = packName
        self.documentCount = documentCount
        self.themeCount = themeCount
        self.layoutReport = layoutReport
        self.contrastReport = contrastReport
        self.liquidGlassDocumentCount = liquidGlassDocumentCount
        self.multiFamilyDocumentCount = multiFamilyDocumentCount
        self.interactiveDocumentCount = interactiveDocumentCount
    }
}

/// Outcome returned when importing a `FichaCatalogPack` into `FichaStore` and optional `FichaThemeStore`.
public struct FichaCatalogPackImportSummary: Equatable, Sendable {
    public let packName: String
    public let importedDocumentIDs: [UUID]
    public let importedThemeIDs: [UUID]
    public let skippedDuplicateDocumentIDs: [UUID]
    public let skippedDuplicateThemeIDs: [UUID]

    public init(
        packName: String,
        importedDocumentIDs: [UUID],
        importedThemeIDs: [UUID],
        skippedDuplicateDocumentIDs: [UUID],
        skippedDuplicateThemeIDs: [UUID]
    ) {
        self.packName = packName
        self.importedDocumentIDs = importedDocumentIDs
        self.importedThemeIDs = importedThemeIDs
        self.skippedDuplicateDocumentIDs = skippedDuplicateDocumentIDs
        self.skippedDuplicateThemeIDs = skippedDuplicateThemeIDs
    }
}

/// Validates, encodes, decodes, preflights, and atomically imports `FichaCatalogPack` bundles.
public struct FichaCatalogPackCodec: Sendable {
    /// Maximum accepted JSON payload size for pack encode/decode (4 MiB).
    public static let maxPackBytes = 4 * 1024 * 1024
    /// Maximum number of widget documents allowed in a single pack.
    public static let maxDocuments = 250
    /// Maximum number of themes allowed in a single pack.
    public static let maxThemes = 100

    private final class LockedCoders: @unchecked Sendable {
        private let lock = NSLock()
        private let encoder: JSONEncoder = {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            encoder.dateEncodingStrategy = .iso8601
            return encoder
        }()
        private let decoder: JSONDecoder = {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return decoder
        }()

        func encode(_ pack: FichaCatalogPack) throws -> Data {
            lock.lock()
            defer { lock.unlock() }
            return try encoder.encode(pack)
        }

        func decode(from data: Data) throws -> FichaCatalogPack {
            lock.lock()
            defer { lock.unlock() }
            return try decoder.decode(FichaCatalogPack.self, from: data)
        }
    }

    private static let coders = LockedCoders()

    public init() {}

    /// Validates schema version, bounds, ID uniqueness, and every contained `WidgetDocument` and `WidgetTheme`.
    public func validate(_ pack: FichaCatalogPack) -> [FichaCatalogPackError] {
        var errors: [FichaCatalogPackError] = []

        if pack.schemaVersion < 1 || pack.schemaVersion > FichaCatalogPack.currentSchemaVersion {
            errors.append(.unsupportedSchemaVersion(
                found: pack.schemaVersion,
                maxSupported: FichaCatalogPack.currentSchemaVersion
            ))
        }

        if pack.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append(.emptyPackName)
        }

        if pack.documents.isEmpty && pack.themes.isEmpty {
            errors.append(.emptyPack)
        }

        if pack.documents.count > Self.maxDocuments {
            errors.append(.tooManyDocuments(count: pack.documents.count, limit: Self.maxDocuments))
        }

        if pack.themes.count > Self.maxThemes {
            errors.append(.tooManyThemes(count: pack.themes.count, limit: Self.maxThemes))
        }

        let validator = FichaValidator()

        var seenDocIDs: Set<UUID> = []
        seenDocIDs.reserveCapacity(pack.documents.count)
        for document in pack.documents {
            if !seenDocIDs.insert(document.id).inserted {
                errors.append(.duplicateDocumentID(document.id))
            }
            let docErrors = validator.validate(document)
            if !docErrors.isEmpty {
                errors.append(.invalidDocument(documentID: document.id, documentName: document.name, errors: docErrors))
            }
        }

        var seenThemeIDs: Set<UUID> = []
        seenThemeIDs.reserveCapacity(pack.themes.count)
        for theme in pack.themes {
            if !seenThemeIDs.insert(theme.id).inserted {
                errors.append(.duplicateThemeID(theme.id))
            }
            let themeErrors = validator.validateTheme(theme)
            if !themeErrors.isEmpty {
                errors.append(.invalidTheme(themeID: theme.id, themeName: theme.name, errors: themeErrors))
            }
        }

        return errors
    }

    /// Validates and encodes a `FichaCatalogPack` as pretty-printed, sorted-key ISO-8601 JSON.
    public func encode(_ pack: FichaCatalogPack) throws -> String {
        if let firstError = validate(pack).first {
            throw firstError
        }
        let data = try Self.coders.encode(pack)
        if data.count > Self.maxPackBytes {
            throw FichaCatalogPackError.packTooLarge(bytes: data.count, limit: Self.maxPackBytes)
        }
        return String(decoding: data, as: UTF8.self)
    }

    /// Decodes and fully validates a `.ficha-pack.json` payload.
    public func decode(_ json: String) throws -> FichaCatalogPack {
        let byteCount = json.utf8.count
        if byteCount > Self.maxPackBytes {
            throw FichaCatalogPackError.packTooLarge(bytes: byteCount, limit: Self.maxPackBytes)
        }
        guard let data = json.data(using: .utf8) else {
            throw FichaCatalogPackError.invalidJSON("Unable to encode string as UTF-8.")
        }
        let pack: FichaCatalogPack
        do {
            pack = try Self.coders.decode(from: data)
        } catch {
            throw FichaCatalogPackError.invalidJSON(error.localizedDescription)
        }
        if let firstError = validate(pack).first {
            throw firstError
        }
        return pack
    }

    /// Runs `FichaLayoutAuditor`, `FichaThemeContrastAuditor`, and `FichaCatalogQualityAnalyzer`
    /// across all widgets and bundled/attached themes in `pack`.
    public func preflight(_ pack: FichaCatalogPack) -> FichaCatalogPackPreflight {
        let layoutReport = FichaLayoutAuditor().auditReport(pack.documents)

        var seenThemes: Set<UUID> = []
        var auditedThemes: [WidgetTheme] = []
        for theme in pack.themes where seenThemes.insert(theme.id).inserted {
            auditedThemes.append(theme)
        }
        for document in pack.documents {
            if let attached = document.theme, seenThemes.insert(attached.id).inserted {
                auditedThemes.append(attached)
            }
        }
        let contrastReport = FichaThemeContrastAuditor.auditAll(auditedThemes)

        var liquidGlassCount = 0
        var multiFamilyCount = 0
        var interactiveCount = 0
        for document in pack.documents {
            let score = FichaCatalogQualityAnalyzer.analyze(document)
            if score.isLiquidGlass { liquidGlassCount += 1 }
            if score.isMultiFamily { multiFamilyCount += 1 }
            if score.isInteractive { interactiveCount += 1 }
        }

        return FichaCatalogPackPreflight(
            packName: pack.name,
            documentCount: pack.documents.count,
            themeCount: auditedThemes.count,
            layoutReport: layoutReport,
            contrastReport: contrastReport,
            liquidGlassDocumentCount: liquidGlassCount,
            multiFamilyDocumentCount: multiFamilyCount,
            interactiveDocumentCount: interactiveCount
        )
    }

    /// Atomically validates and imports a pack JSON payload into `documentStore` and optional `themeStore`.
    /// Neither store is mutated if decoding or validation fails.
    @MainActor
    public func importPack(
        _ json: String,
        into documentStore: FichaStore,
        themeStore: FichaThemeStore? = nil,
        overwriteExisting: Bool = true
    ) throws -> FichaCatalogPackImportSummary {
        let pack = try decode(json)

        var importedDocIDs: [UUID] = []
        var skippedDocIDs: [UUID] = []
        for document in pack.documents {
            let alreadyExists = documentStore.document(id: document.id) != nil
            if alreadyExists && !overwriteExisting {
                skippedDocIDs.append(document.id)
                continue
            }
            documentStore.upsert(document)
            importedDocIDs.append(document.id)
        }

        var importedThemeIDs: [UUID] = []
        var skippedThemeIDs: [UUID] = []
        if let themeStore {
            let builtInIDs = Set(FichaThemes.all.map(\.id))
            let existingCustomIDs = Set(themeStore.customThemes.map(\.id))
            for theme in pack.themes {
                // Never duplicate built-in themes into `customThemes` (keeps `allThemes` IDs unique).
                if builtInIDs.contains(theme.id) {
                    skippedThemeIDs.append(theme.id)
                    continue
                }
                if existingCustomIDs.contains(theme.id) && !overwriteExisting {
                    skippedThemeIDs.append(theme.id)
                    continue
                }
                themeStore.upsert(theme)
                importedThemeIDs.append(theme.id)
            }
        }

        return FichaCatalogPackImportSummary(
            packName: pack.name,
            importedDocumentIDs: importedDocIDs,
            importedThemeIDs: importedThemeIDs,
            skippedDuplicateDocumentIDs: skippedDocIDs,
            skippedDuplicateThemeIDs: skippedThemeIDs
        )
    }

    /// Returns `true` when `json` parses as a top-level JSON object carrying catalog pack fields
    /// (`documents` array or `schemaVersion`), distinguishing `.ficha-pack.json` bundles from
    /// single `WidgetDocument` specs.
    public static func looksLikePackJSON(_ json: String) -> Bool {
        let trimmed = json.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              trimmed.utf8.count <= maxPackBytes,
              trimmed.first == "{",
              let data = trimmed.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return false
        }
        return object["documents"] is [Any] || object["schemaVersion"] != nil
    }

    /// Builds a curated showcase pack from `FichaPresets.catalog` and `FichaThemes.all`.
    public static func starterPack(
        name: String = "Ficha Liquid Glass Showcase",
        category: PresetCategory? = nil,
        liquidGlassOnly: Bool = true,
        exportedAt: Date = Date()
    ) -> FichaCatalogPack {
        let documents = FichaPresets.catalog.compactMap { entry -> WidgetDocument? in
            if let category, entry.category != category {
                return nil
            }
            if liquidGlassOnly {
                let score = FichaCatalogQualityAnalyzer.analyze(entry.document)
                guard score.isLiquidGlass else { return nil }
            }
            return entry.document
        }
        let themes = FichaThemes.all.filter { !liquidGlassOnly || $0.background.type == .liquidGlass }
        return FichaCatalogPack(
            name: name,
            summary: liquidGlassOnly
                ? "Curated Liquid Glass widgets and companion glass themes."
                : "Curated Ficha widget catalog pack.",
            author: "Ficha",
            exportedAt: exportedAt,
            documents: documents,
            themes: themes
        )
    }
}
