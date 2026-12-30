import SwiftUI
import Foundation
import FichaCore

/// Broad categories for browsing curated SF Symbols without scrolling all 100 entries.
enum SFSymbolCategory: String, CaseIterable, Identifiable, Hashable {
    case weather
    case time
    case travel
    case health
    case data
    case media
    case communication
    case system

    var id: String { rawValue }

    var title: String {
        switch self {
        case .weather: "Weather"
        case .time: "Time"
        case .travel: "Travel"
        case .health: "Health"
        case .data: "Data"
        case .media: "Media"
        case .communication: "Social"
        case .system: "System"
        }
    }
}

/// A curated SF Symbol entry with search keywords and category metadata.
struct CuratedSFSymbol: Identifiable, Hashable {
    let name: String
    let keywords: String
    let category: SFSymbolCategory
    let searchableText: String

    var id: String { name }

    init(name: String, keywords: String, category: SFSymbolCategory) {
        self.name = name
        self.keywords = keywords
        self.category = category
        self.searchableText = "\(name) \(keywords) \(category.title)".lowercased()
    }
}

/// Curated set of SF Symbols that read well in widgets across Home Screen, Lock Screen, and macOS.
enum SFSymbolCatalog {
    static let symbols: [CuratedSFSymbol] = [
        CuratedSFSymbol(name: "sun.max.fill", keywords: "weather sunny day bright", category: .weather),
        CuratedSFSymbol(name: "sun.horizon.fill", keywords: "weather sunrise sunset", category: .weather),
        CuratedSFSymbol(name: "moon.stars.fill", keywords: "weather night sleep dark", category: .weather),
        CuratedSFSymbol(name: "cloud.sun.fill", keywords: "weather partly cloudy", category: .weather),
        CuratedSFSymbol(name: "cloud.fill", keywords: "weather cloudy overcast", category: .weather),
        CuratedSFSymbol(name: "cloud.rain.fill", keywords: "weather rain wet", category: .weather),
        CuratedSFSymbol(name: "cloud.snow.fill", keywords: "weather snow cold", category: .weather),
        CuratedSFSymbol(name: "cloud.bolt.fill", keywords: "weather storm thunder lightning", category: .weather),
        CuratedSFSymbol(name: "wind", keywords: "weather windy breeze", category: .weather),
        CuratedSFSymbol(name: "thermometer.medium", keywords: "weather temperature heat", category: .weather),
        CuratedSFSymbol(name: "drop.fill", keywords: "weather water humidity rain", category: .weather),
        CuratedSFSymbol(name: "flame.fill", keywords: "fire streak hot", category: .health),
        CuratedSFSymbol(name: "bolt.fill", keywords: "energy power electric", category: .system),
        CuratedSFSymbol(name: "battery.100", keywords: "battery charge power", category: .system),
        CuratedSFSymbol(name: "wifi", keywords: "network signal wireless", category: .system),
        CuratedSFSymbol(name: "heart.fill", keywords: "health love favorite", category: .health),
        CuratedSFSymbol(name: "star.fill", keywords: "favorite rating star", category: .communication),
        CuratedSFSymbol(name: "sparkles", keywords: "magic ai highlight", category: .system),
        CuratedSFSymbol(name: "calendar", keywords: "date schedule event", category: .time),
        CuratedSFSymbol(name: "clock.fill", keywords: "time clock schedule", category: .time),
        CuratedSFSymbol(name: "timer", keywords: "countdown stopwatch time", category: .time),
        CuratedSFSymbol(name: "alarm.fill", keywords: "alarm wake reminder", category: .time),
        CuratedSFSymbol(name: "bell.fill", keywords: "notification alert reminder", category: .time),
        CuratedSFSymbol(name: "map.fill", keywords: "map location travel", category: .travel),
        CuratedSFSymbol(name: "location.fill", keywords: "gps location pin", category: .travel),
        CuratedSFSymbol(name: "house.fill", keywords: "home smart house", category: .travel),
        CuratedSFSymbol(name: "building.2.fill", keywords: "city office building", category: .travel),
        CuratedSFSymbol(name: "car.fill", keywords: "travel driving commute", category: .travel),
        CuratedSFSymbol(name: "airplane", keywords: "travel flight trip", category: .travel),
        CuratedSFSymbol(name: "tram.fill", keywords: "transit train commute", category: .travel),
        CuratedSFSymbol(name: "bicycle", keywords: "bike cycling commute", category: .health),
        CuratedSFSymbol(name: "figure.walk", keywords: "steps walking fitness", category: .health),
        CuratedSFSymbol(name: "figure.run", keywords: "run fitness exercise", category: .health),
        CuratedSFSymbol(name: "dumbbell.fill", keywords: "fitness workout gym", category: .health),
        CuratedSFSymbol(name: "fork.knife", keywords: "food meal eat", category: .health),
        CuratedSFSymbol(name: "cup.and.saucer.fill", keywords: "coffee tea drink", category: .health),
        CuratedSFSymbol(name: "cart.fill", keywords: "shopping grocery cart", category: .data),
        CuratedSFSymbol(name: "bag.fill", keywords: "shopping bag store", category: .data),
        CuratedSFSymbol(name: "creditcard.fill", keywords: "money finance card", category: .data),
        CuratedSFSymbol(name: "dollarsign.circle.fill", keywords: "money finance price", category: .data),
        CuratedSFSymbol(name: "chart.bar.fill", keywords: "data chart analytics", category: .data),
        CuratedSFSymbol(name: "chart.pie.fill", keywords: "data chart stats", category: .data),
        CuratedSFSymbol(name: "chart.line.uptrend.xyaxis", keywords: "data trend graph", category: .data),
        CuratedSFSymbol(name: "gauge.medium", keywords: "speed gauge meter", category: .data),
        CuratedSFSymbol(name: "speedometer", keywords: "speed gauge performance", category: .data),
        CuratedSFSymbol(name: "waveform", keywords: "audio sound voice", category: .media),
        CuratedSFSymbol(name: "music.note", keywords: "music song audio", category: .media),
        CuratedSFSymbol(name: "headphones", keywords: "audio music listen", category: .media),
        CuratedSFSymbol(name: "play.fill", keywords: "media play start", category: .media),
        CuratedSFSymbol(name: "pause.fill", keywords: "media pause stop", category: .media),
        CuratedSFSymbol(name: "stop.fill", keywords: "media stop", category: .media),
        CuratedSFSymbol(name: "mic.fill", keywords: "audio microphone record", category: .media),
        CuratedSFSymbol(name: "camera.fill", keywords: "photo camera capture", category: .media),
        CuratedSFSymbol(name: "photo.fill", keywords: "photo image picture", category: .media),
        CuratedSFSymbol(name: "video.fill", keywords: "video movie film", category: .media),
        CuratedSFSymbol(name: "envelope.fill", keywords: "mail email message", category: .communication),
        CuratedSFSymbol(name: "message.fill", keywords: "chat message text", category: .communication),
        CuratedSFSymbol(name: "phone.fill", keywords: "call phone contact", category: .communication),
        CuratedSFSymbol(name: "paperplane.fill", keywords: "send share telegram", category: .communication),
        CuratedSFSymbol(name: "bookmark.fill", keywords: "save bookmark favorite", category: .communication),
        CuratedSFSymbol(name: "flag.fill", keywords: "flag goal milestone", category: .communication),
        CuratedSFSymbol(name: "checkmark.circle.fill", keywords: "done complete check", category: .system),
        CuratedSFSymbol(name: "exclamationmark.triangle.fill", keywords: "warning alert error", category: .system),
        CuratedSFSymbol(name: "info.circle.fill", keywords: "info information help", category: .system),
        CuratedSFSymbol(name: "questionmark.circle.fill", keywords: "help question", category: .system),
        CuratedSFSymbol(name: "gearshape.fill", keywords: "settings gear config", category: .system),
        CuratedSFSymbol(name: "slider.horizontal.3", keywords: "settings adjust sliders", category: .system),
        CuratedSFSymbol(name: "square.grid.2x2.fill", keywords: "grid apps layout", category: .system),
        CuratedSFSymbol(name: "list.bullet", keywords: "list tasks checklist", category: .system),
        CuratedSFSymbol(name: "rectangle.stack.fill", keywords: "widgets stack layers", category: .system),
        CuratedSFSymbol(name: "book.fill", keywords: "read book study", category: .communication),
        CuratedSFSymbol(name: "graduationcap.fill", keywords: "school study education", category: .communication),
        CuratedSFSymbol(name: "briefcase.fill", keywords: "work job business", category: .data),
        CuratedSFSymbol(name: "hammer.fill", keywords: "build tools diy", category: .system),
        CuratedSFSymbol(name: "wrench.and.screwdriver.fill", keywords: "tools repair fix", category: .system),
        CuratedSFSymbol(name: "paintbrush.fill", keywords: "design art paint", category: .media),
        CuratedSFSymbol(name: "leaf.fill", keywords: "nature eco plant", category: .weather),
        CuratedSFSymbol(name: "tree.fill", keywords: "nature forest plant", category: .weather),
        CuratedSFSymbol(name: "globe", keywords: "world travel web", category: .travel),
        CuratedSFSymbol(name: "eye.fill", keywords: "view watch visibility", category: .system),
        CuratedSFSymbol(name: "hand.tap.fill", keywords: "tap touch interactive", category: .system),
        CuratedSFSymbol(name: "arrow.clockwise", keywords: "refresh reload sync", category: .system),
        CuratedSFSymbol(name: "arrow.up", keywords: "up trend increase", category: .data),
        CuratedSFSymbol(name: "arrow.down", keywords: "down trend decrease", category: .data),
        CuratedSFSymbol(name: "plus", keywords: "add create new", category: .system),
        CuratedSFSymbol(name: "minus", keywords: "remove subtract", category: .system),
        CuratedSFSymbol(name: "trash.fill", keywords: "delete remove trash", category: .system),
        CuratedSFSymbol(name: "pencil", keywords: "edit write draw", category: .system),
        CuratedSFSymbol(name: "doc.text.fill", keywords: "document note text", category: .system),
        CuratedSFSymbol(name: "folder.fill", keywords: "folder files", category: .system),
        CuratedSFSymbol(name: "link", keywords: "url link chain", category: .system),
        CuratedSFSymbol(name: "person.fill", keywords: "user profile person", category: .communication),
        CuratedSFSymbol(name: "person.2.fill", keywords: "people users group", category: .communication),
        CuratedSFSymbol(name: "face.smiling.fill", keywords: "mood happy smile", category: .health),
        CuratedSFSymbol(name: "brain.head.profile", keywords: "mind focus think", category: .health),
        CuratedSFSymbol(name: "lock.fill", keywords: "security lock private", category: .system),
        CuratedSFSymbol(name: "key.fill", keywords: "security key password", category: .system),
        CuratedSFSymbol(name: "shield.fill", keywords: "security protect shield", category: .system),
        CuratedSFSymbol(name: "eye.slash.fill", keywords: "privacy hidden hide", category: .system),
        CuratedSFSymbol(name: "bed.double.fill", keywords: "sleep standby night rest", category: .health),
        CuratedSFSymbol(name: "waveform.path.ecg", keywords: "heart health readiness vitals ecg", category: .health),
        CuratedSFSymbol(name: "lungs.fill", keywords: "breath meditation mindfulness health", category: .health),
        CuratedSFSymbol(name: "trophy.fill", keywords: "goal award streak winner", category: .health),
        CuratedSFSymbol(name: "snowflake", keywords: "weather snow powder winter ski", category: .weather),
        CuratedSFSymbol(name: "water.waves", keywords: "ocean tide surf marine weather", category: .weather),
        CuratedSFSymbol(name: "humidity.fill", keywords: "weather moisture dew humidity", category: .weather),
        CuratedSFSymbol(name: "aqi.medium", keywords: "air quality pollen environment", category: .weather),
        CuratedSFSymbol(name: "chart.xyaxis.line", keywords: "sparkline trend graph analytics", category: .data),
        CuratedSFSymbol(name: "gauge.with.dots.needle.67percent", keywords: "readiness dial meter gauge", category: .data),
        CuratedSFSymbol(name: "cpu.fill", keywords: "developer cpu system compute", category: .data),
        CuratedSFSymbol(name: "memorychip.fill", keywords: "developer ram memory hardware", category: .data),
        CuratedSFSymbol(name: "terminal.fill", keywords: "developer cli code shell", category: .data),
        CuratedSFSymbol(name: "checklist", keywords: "habit tasks todo routine", category: .system),
        CuratedSFSymbol(name: "sparkles.rectangle.stack", keywords: "liquid glass showcase widgets", category: .system),
        CuratedSFSymbol(name: "applewatch", keywords: "watch device wearable battery", category: .system),
        CuratedSFSymbol(name: "iphone", keywords: "phone device mobile battery", category: .system),
        CuratedSFSymbol(name: "macbook", keywords: "laptop mac desktop computer", category: .system)
    ]

    static func matches(_ query: String, category: SFSymbolCategory? = nil) -> [CuratedSFSymbol] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !trimmed.isEmpty || category != nil else { return symbols }
        return symbols.filter { symbol in
            if let category, symbol.category != category { return false }
            return trimmed.isEmpty || symbol.searchableText.contains(trimmed)
        }
    }
}

/// Searchable, categorized SF Symbol picker sheet used by the node inspector.
struct SFSymbolPicker: View {
    @Binding var selection: String
    var title: String = "Choose Symbol"

    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var searchText = ""
    @State private var selectedCategory: SFSymbolCategory?

    private var trimmedSearch: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canApplyCustomSymbol: Bool {
        !trimmedSearch.isEmpty && !trimmedSearch.contains(" ") && !results.contains { $0.name == trimmedSearch }
    }

    private var results: [CuratedSFSymbol] {
        SFSymbolCatalog.matches(searchText, category: selectedCategory)
    }

    private var columns: [GridItem] {
        [GridItem(.adaptive(minimum: 88), spacing: 10)]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    categoryFilterBar

                    if !selection.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        HStack(spacing: 8) {
                            Image(systemName: selection)
                                .font(.title3)
                                .foregroundStyle(.tint)
                                .accessibilityHidden(true)
                            Text(selection)
                                .font(.caption.monospaced())
                                .foregroundStyle(.secondary)
                                .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 4)
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel(Text("Selected symbol: \(selection)"))
                    }

                    if canApplyCustomSymbol {
                        Button {
                            selection = trimmedSearch
                            dismiss()
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: trimmedSearch)
                                    .font(.title3)
                                    .foregroundStyle(.tint)
                                    .frame(width: 28)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Use Custom Symbol")
                                        .font(.subheadline.weight(.semibold))
                                    Text(trimmedSearch)
                                        .font(.caption.monospaced())
                                        .foregroundStyle(.secondary)
                                }
                                Spacer(minLength: 0)
                                Image(systemName: "arrow.right.circle.fill")
                                    .foregroundStyle(.tint)
                            }
                            .padding(10)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(Color.accentColor.opacity(0.10))
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    if results.isEmpty {
                        ContentUnavailableView {
                            Label("No Symbols Found", systemImage: "magnifyingglass")
                        } description: {
                            Text("Try a name or keyword like weather, fitness, or chart.")
                        } actions: {
                            if selectedCategory != nil || !searchText.isEmpty {
                                Button("Clear Filters") {
                                    searchText = ""
                                    selectedCategory = nil
                                }
                                .buttonStyle(.borderedProminent)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 24)
                    } else {
                        LazyVGrid(columns: columns, spacing: 10) {
                            ForEach(results) { symbol in
                                SymbolTile(
                                    name: symbol.name,
                                    isSelected: selection == symbol.name,
                                    isAccessibilitySize: dynamicTypeSize.isAccessibilitySize
                                ) {
                                    selection = symbol.name
                                    dismiss()
                                }
                                .equatable()
                            }
                        }
                    }
                }
                .padding()
            }
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
            .navigationTitle(title)
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .searchable(text: $searchText, prompt: "Search symbols")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: "checkmark") { dismiss() }
                        .keyboardShortcut(.defaultAction)
                }
            }
            .duoDisableVerticalToolbar()
        }
    }

    private var categoryFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                categoryChip(title: "All", isSelected: selectedCategory == nil) {
                    selectedCategory = nil
                }
                ForEach(SFSymbolCategory.allCases) { category in
                    categoryChip(title: category.title, isSelected: selectedCategory == category) {
                        selectedCategory = category
                    }
                }
            }
        }
    }

    private func categoryChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                Capsule().fill(isSelected ? Color.accentColor : Color.secondary.opacity(0.14))
            )
            .foregroundStyle(isSelected ? .white : .primary)
            .buttonStyle(.plain)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct SymbolTile: View, Equatable {
    let name: String
    let isSelected: Bool
    let isAccessibilitySize: Bool
    let onSelect: () -> Void

    nonisolated static func == (lhs: SymbolTile, rhs: SymbolTile) -> Bool {
        lhs.name == rhs.name
            && lhs.isSelected == rhs.isSelected
            && lhs.isAccessibilitySize == rhs.isAccessibilitySize
    }

    var body: some View {
        Button(action: onSelect) {
            VStack(spacing: 6) {
                Image(systemName: name)
                    .font(.title3)
                    .frame(height: 26)
                Text(name)
                    .font(.caption2)
                    .lineLimit(isAccessibilitySize ? nil : 1)
                    .minimumScaleFactor(0.6)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, minHeight: 64)
            .padding(.horizontal, 4)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(isSelected ? Color.accentColor.opacity(0.16) : Color.secondary.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(isSelected ? Color.accentColor.opacity(0.7) : Color.clear, lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(name))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
