import SwiftUI
import FichaCore

extension DocumentInspectorView {
    /// Always includes the document's current interval (e.g. 45 from imported JSON) so the Picker
    /// never has a selection that matches no tag.
    var refreshOptions: [Int] {
        Array(Set(baseRefreshOptions + [document.refreshMinutes])).sorted()
    }

    var headerKeys: [String] {
        (document.dataSource?.headers ?? [:]).keys.sorted()
    }

    // MARK: Bindings

    func docBinding<T: Equatable>(_ keyPath: WritableKeyPath<WidgetDocument, T>) -> Binding<T> {
        Binding(
            get: { document[keyPath: keyPath] },
            set: { newValue in
                guard document[keyPath: keyPath] != newValue else { return }
                document[keyPath: keyPath] = newValue
                onChange()
            }
        )
    }

    func optionalBinding(_ keyPath: WritableKeyPath<WidgetDocument, String?>) -> Binding<String> {
        Binding(
            get: { document[keyPath: keyPath] ?? "" },
            set: { raw in
                let newValue: String? = raw.isEmpty ? nil : raw
                guard document[keyPath: keyPath] != newValue else { return }
                document[keyPath: keyPath] = newValue
                onChange()
            }
        )
    }

    var themeSelectionBinding: Binding<UUID?> {
        Binding(
            get: { document.theme?.id },
            set: { selectedID in
                if let selectedID,
                   let chosen = themeStore.allThemes.first(where: { $0.id == selectedID }) {
                    document.theme = chosen
                } else {
                    document.theme = nil
                }
                onChange()
            }
        )
    }

    var accentBinding: Binding<String?> {
        Binding(
            get: { document.accentHex },
            set: { newValue in
                guard let newValue, newValue != document.accentHex else { return }
                document.accentHex = newValue
                onChange()
            }
        )
    }

    var backgroundTypeBinding: Binding<WidgetBackground.Kind> {
        Binding(
            get: { document.background.type },
            set: { newType in
                guard document.background.type != newType else { return }
                var background = document.background
                background.type = newType
                switch newType {
                case .solid:
                    if background.hex == nil {
                        background.hex = background.startHex ?? "#111827"
                    }
                case .gradient:
                    if background.startHex == nil { background.startHex = background.hex ?? "#0F172A" }
                    if background.endHex == nil { background.endHex = "#1E293B" }
                    if background.direction == nil { background.direction = .topLeadingToBottomTrailing }
                case .system, .liquidGlass:
                    break
                }
                document.background = background
                onChange()
            }
        )
    }

    func backgroundHexBinding(
        _ keyPath: WritableKeyPath<WidgetBackground, String?>,
        fallback: String
    ) -> Binding<String?> {
        Binding(
            get: { document.background[keyPath: keyPath] ?? fallback },
            set: { newValue in
                guard let newValue else { return }
                var background = document.background
                guard background[keyPath: keyPath] != newValue else { return }
                background[keyPath: keyPath] = newValue
                document.background = background
                onChange()
            }
        )
    }

    var backgroundDirectionBinding: Binding<WidgetGradientDirection> {
        Binding(
            get: { document.background.direction ?? .topLeadingToBottomTrailing },
            set: { newDirection in
                let current = document.background.direction ?? .topLeadingToBottomTrailing
                guard current != newDirection else { return }
                var background = document.background
                background.direction = newDirection
                document.background = background
                onChange()
            }
        )
    }

    var dataSourceURLBinding: Binding<String> {
        Binding(
            get: { document.dataSource?.url ?? "" },
            set: { raw in
                let newValue: String? = raw.isEmpty ? nil : raw
                guard document.dataSource?.url != newValue else { return }
                var source = document.dataSource ?? WidgetDataSource()
                source.url = newValue
                commitDataSource(source)
            }
        )
    }

    var sampleJSONBinding: Binding<String> {
        Binding(
            get: { document.dataSource?.sampleJSON ?? "" },
            set: { newValue in
                guard (document.dataSource?.sampleJSON ?? "") != newValue else { return }
                var source = document.dataSource ?? WidgetDataSource()
                source.sampleJSON = newValue.isEmpty ? nil : newValue
                commitDataSource(source)
                onSampleJSONChange(newValue)
            }
        )
    }

    func headerValueBinding(_ key: String) -> Binding<String> {
        Binding(
            get: { document.dataSource?.headers?[key] ?? "" },
            set: { raw in
                guard (document.dataSource?.headers?[key] ?? "") != raw else { return }
                var source = document.dataSource ?? WidgetDataSource()
                var headers = source.headers ?? [:]
                headers[key] = raw
                source.headers = headers
                commitDataSource(source)
            }
        )
    }

    var relevanceEnabledBinding: Binding<Bool> {
        Binding(
            get: { document.relevance != nil },
            set: { isOn in
                if isOn {
                    guard document.relevance == nil else { return }
                    document.relevance = WidgetRelevance(score: 50, durationMinutes: 60)
                } else {
                    guard document.relevance != nil else { return }
                    document.relevance = nil
                }
                onChange()
            }
        )
    }

    var relevanceScoreBinding: Binding<Double?> {
        Binding(
            get: { document.relevance?.score },
            set: { newValue in
                guard let newValue else { return }
                guard document.relevance?.score != newValue else { return }
                var relevance = document.relevance ?? WidgetRelevance(score: newValue, durationMinutes: 60)
                relevance.score = newValue
                document.relevance = relevance
                onChange()
            }
        )
    }

    var relevanceDurationBinding: Binding<Int?> {
        Binding(
            get: { document.relevance?.durationMinutes },
            set: { newValue in
                guard document.relevance?.durationMinutes != newValue else { return }
                var relevance = document.relevance ?? WidgetRelevance(score: 50, durationMinutes: newValue)
                relevance.durationMinutes = newValue
                document.relevance = relevance
                onChange()
            }
        )
    }

    // MARK: Actions

    func commitDataSource(_ source: WidgetDataSource) {
        let isEmpty = source.url == nil && source.headers == nil && source.sampleJSON == nil
        document.dataSource = isEmpty ? nil : source
        onChange()
    }

    func addHeader() {
        let key = newHeaderKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else { return }
        var source = document.dataSource ?? WidgetDataSource()
        var headers = source.headers ?? [:]
        headers[key] = newHeaderValue
        source.headers = headers
        newHeaderKey = ""
        newHeaderValue = ""
        commitDataSource(source)
    }

    func removeHeader(_ key: String) {
        var source = document.dataSource ?? WidgetDataSource()
        var headers = source.headers ?? [:]
        guard headers.removeValue(forKey: key) != nil else { return }
        source.headers = headers.isEmpty ? nil : headers
        commitDataSource(source)
    }

    @MainActor
    func testFetch() async {
        isFetching = true
        lastFetchedSampleJSON = nil
        defer { isFetching = false }
        let source = document.dataSource ?? WidgetDataSource()
        let data = await FichaDataFetcher().fetchData(for: source, allowNetwork: true)
        let keys = data.keys.sorted()
        if keys.isEmpty {
            fetchStatus = "No data returned. Check the URL or add sample JSON."
        } else {
            let preview = keys.prefix(6).joined(separator: ", ")
            fetchStatus = "Loaded \(keys.count) key(s): \(preview)"
            if JSONSerialization.isValidJSONObject(data),
               let encoded = try? JSONSerialization.data(withJSONObject: data, options: [.prettyPrinted, .sortedKeys]),
               encoded.count <= FichaValidator.maxSampleJSONBytes {
                lastFetchedSampleJSON = String(decoding: encoded, as: UTF8.self)
            }
            onFetchResult(data)
        }
    }

    func applyFetchedSampleJSON() {
        guard let json = lastFetchedSampleJSON else { return }
        var source = document.dataSource ?? WidgetDataSource()
        source.sampleJSON = json
        commitDataSource(source)
        onSampleJSONChange(json)
        lastFetchedSampleJSON = nil
        fetchStatus = "Saved fetched payload as offline Sample JSON."
    }

    func formatSampleJSON() {
        guard let raw = document.dataSource?.sampleJSON,
              let data = raw.data(using: .utf8),
              let parsed = try? JSONSerialization.jsonObject(with: data),
              JSONSerialization.isValidJSONObject(parsed),
              let pretty = try? JSONSerialization.data(withJSONObject: parsed, options: [.prettyPrinted, .sortedKeys]) else {
            fetchStatus = "Sample JSON could not be formatted — check JSON syntax."
            return
        }
        let formatted = String(decoding: pretty, as: UTF8.self)
        var source = document.dataSource ?? WidgetDataSource()
        source.sampleJSON = formatted
        commitDataSource(source)
        onSampleJSONChange(formatted)
        fetchStatus = "Formatted Sample JSON."
    }

    // MARK: Labels

    func refreshLabel(_ minutes: Int) -> String {
        if minutes >= 60, minutes % 60 == 0 {
            return "\(minutes / 60)h"
        }
        return "\(minutes)m"
    }

    func backgroundKindTitle(_ kind: WidgetBackground.Kind) -> String {
        switch kind {
        case .solid: "Solid"
        case .gradient: "Gradient"
        case .system: "System"
        case .liquidGlass: "Liquid Glass"
        }
    }

    func gradientDirectionTitle(_ direction: WidgetGradientDirection) -> String {
        switch direction {
        case .topToBottom: "Top to Bottom"
        case .leadingToTrailing: "Leading to Trailing"
        case .topLeadingToBottomTrailing: "Diagonal"
        }
    }
}
