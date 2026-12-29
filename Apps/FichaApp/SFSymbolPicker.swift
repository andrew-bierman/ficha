import SwiftUI
import Foundation
import FichaCore

/// A curated SF Symbol entry with search keywords.
struct CuratedSFSymbol: Identifiable, Hashable {
    let name: String
    let keywords: String

    var id: String { name }
}

/// Curated set of SF Symbols that read well in widgets across Home Screen, Lock Screen, and macOS.
enum SFSymbolCatalog {
    static let symbols: [CuratedSFSymbol] = [
        CuratedSFSymbol(name: "sun.max.fill", keywords: "weather sunny day bright"),
        CuratedSFSymbol(name: "sun.horizon.fill", keywords: "weather sunrise sunset"),
        CuratedSFSymbol(name: "moon.stars.fill", keywords: "weather night sleep dark"),
        CuratedSFSymbol(name: "cloud.sun.fill", keywords: "weather partly cloudy"),
        CuratedSFSymbol(name: "cloud.fill", keywords: "weather cloudy overcast"),
        CuratedSFSymbol(name: "cloud.rain.fill", keywords: "weather rain wet"),
        CuratedSFSymbol(name: "cloud.snow.fill", keywords: "weather snow cold"),
        CuratedSFSymbol(name: "cloud.bolt.fill", keywords: "weather storm thunder lightning"),
        CuratedSFSymbol(name: "wind", keywords: "weather windy breeze"),
        CuratedSFSymbol(name: "thermometer.medium", keywords: "weather temperature heat"),
        CuratedSFSymbol(name: "drop.fill", keywords: "weather water humidity rain"),
        CuratedSFSymbol(name: "flame.fill", keywords: "fire streak hot"),
        CuratedSFSymbol(name: "bolt.fill", keywords: "energy power electric"),
        CuratedSFSymbol(name: "battery.100", keywords: "battery charge power"),
        CuratedSFSymbol(name: "wifi", keywords: "network signal wireless"),
        CuratedSFSymbol(name: "heart.fill", keywords: "health love favorite"),
        CuratedSFSymbol(name: "star.fill", keywords: "favorite rating star"),
        CuratedSFSymbol(name: "sparkles", keywords: "magic ai highlight"),
        CuratedSFSymbol(name: "calendar", keywords: "date schedule event"),
        CuratedSFSymbol(name: "clock.fill", keywords: "time clock schedule"),
        CuratedSFSymbol(name: "timer", keywords: "countdown stopwatch time"),
        CuratedSFSymbol(name: "alarm.fill", keywords: "alarm wake reminder"),
        CuratedSFSymbol(name: "bell.fill", keywords: "notification alert reminder"),
        CuratedSFSymbol(name: "map.fill", keywords: "map location travel"),
        CuratedSFSymbol(name: "location.fill", keywords: "gps location pin"),
        CuratedSFSymbol(name: "house.fill", keywords: "home smart house"),
        CuratedSFSymbol(name: "building.2.fill", keywords: "city office building"),
        CuratedSFSymbol(name: "car.fill", keywords: "travel driving commute"),
        CuratedSFSymbol(name: "airplane", keywords: "travel flight trip"),
        CuratedSFSymbol(name: "tram.fill", keywords: "transit train commute"),
        CuratedSFSymbol(name: "bicycle", keywords: "bike cycling commute"),
        CuratedSFSymbol(name: "figure.walk", keywords: "steps walking fitness"),
        CuratedSFSymbol(name: "figure.run", keywords: "run fitness exercise"),
        CuratedSFSymbol(name: "dumbbell.fill", keywords: "fitness workout gym"),
        CuratedSFSymbol(name: "fork.knife", keywords: "food meal eat"),
        CuratedSFSymbol(name: "cup.and.saucer.fill", keywords: "coffee tea drink"),
        CuratedSFSymbol(name: "cart.fill", keywords: "shopping grocery cart"),
        CuratedSFSymbol(name: "bag.fill", keywords: "shopping bag store"),
        CuratedSFSymbol(name: "creditcard.fill", keywords: "money finance card"),
        CuratedSFSymbol(name: "dollarsign.circle.fill", keywords: "money finance price"),
        CuratedSFSymbol(name: "chart.bar.fill", keywords: "data chart analytics"),
        CuratedSFSymbol(name: "chart.pie.fill", keywords: "data chart stats"),
        CuratedSFSymbol(name: "chart.line.uptrend.xyaxis", keywords: "data trend graph"),
        CuratedSFSymbol(name: "gauge.medium", keywords: "speed gauge meter"),
        CuratedSFSymbol(name: "speedometer", keywords: "speed gauge performance"),
        CuratedSFSymbol(name: "waveform", keywords: "audio sound voice"),
        CuratedSFSymbol(name: "music.note", keywords: "music song audio"),
        CuratedSFSymbol(name: "headphones", keywords: "audio music listen"),
        CuratedSFSymbol(name: "play.fill", keywords: "media play start"),
        CuratedSFSymbol(name: "pause.fill", keywords: "media pause stop"),
        CuratedSFSymbol(name: "stop.fill", keywords: "media stop"),
        CuratedSFSymbol(name: "mic.fill", keywords: "audio microphone record"),
        CuratedSFSymbol(name: "camera.fill", keywords: "photo camera capture"),
        CuratedSFSymbol(name: "photo.fill", keywords: "photo image picture"),
        CuratedSFSymbol(name: "video.fill", keywords: "video movie film"),
        CuratedSFSymbol(name: "envelope.fill", keywords: "mail email message"),
        CuratedSFSymbol(name: "message.fill", keywords: "chat message text"),
        CuratedSFSymbol(name: "phone.fill", keywords: "call phone contact"),
        CuratedSFSymbol(name: "paperplane.fill", keywords: "send share telegram"),
        CuratedSFSymbol(name: "bookmark.fill", keywords: "save bookmark favorite"),
        CuratedSFSymbol(name: "flag.fill", keywords: "flag goal milestone"),
        CuratedSFSymbol(name: "checkmark.circle.fill", keywords: "done complete check"),
        CuratedSFSymbol(name: "exclamationmark.triangle.fill", keywords: "warning alert error"),
        CuratedSFSymbol(name: "info.circle.fill", keywords: "info information help"),
        CuratedSFSymbol(name: "questionmark.circle.fill", keywords: "help question"),
        CuratedSFSymbol(name: "gearshape.fill", keywords: "settings gear config"),
        CuratedSFSymbol(name: "slider.horizontal.3", keywords: "settings adjust sliders"),
        CuratedSFSymbol(name: "square.grid.2x2.fill", keywords: "grid apps layout"),
        CuratedSFSymbol(name: "list.bullet", keywords: "list tasks checklist"),
        CuratedSFSymbol(name: "rectangle.stack.fill", keywords: "widgets stack layers"),
        CuratedSFSymbol(name: "book.fill", keywords: "read book study"),
        CuratedSFSymbol(name: "graduationcap.fill", keywords: "school study education"),
        CuratedSFSymbol(name: "briefcase.fill", keywords: "work job business"),
        CuratedSFSymbol(name: "hammer.fill", keywords: "build tools diy"),
        CuratedSFSymbol(name: "wrench.and.screwdriver.fill", keywords: "tools repair fix"),
        CuratedSFSymbol(name: "paintbrush.fill", keywords: "design art paint"),
        CuratedSFSymbol(name: "leaf.fill", keywords: "nature eco plant"),
        CuratedSFSymbol(name: "tree.fill", keywords: "nature forest plant"),
        CuratedSFSymbol(name: "globe", keywords: "world travel web"),
        CuratedSFSymbol(name: "eye.fill", keywords: "view watch visibility"),
        CuratedSFSymbol(name: "hand.tap.fill", keywords: "tap touch interactive"),
        CuratedSFSymbol(name: "arrow.clockwise", keywords: "refresh reload sync"),
        CuratedSFSymbol(name: "arrow.up", keywords: "up trend increase"),
        CuratedSFSymbol(name: "arrow.down", keywords: "down trend decrease"),
        CuratedSFSymbol(name: "plus", keywords: "add create new"),
        CuratedSFSymbol(name: "minus", keywords: "remove subtract"),
        CuratedSFSymbol(name: "trash.fill", keywords: "delete remove trash"),
        CuratedSFSymbol(name: "pencil", keywords: "edit write draw"),
        CuratedSFSymbol(name: "doc.text.fill", keywords: "document note text"),
        CuratedSFSymbol(name: "folder.fill", keywords: "folder files"),
        CuratedSFSymbol(name: "link", keywords: "url link chain"),
        CuratedSFSymbol(name: "person.fill", keywords: "user profile person"),
        CuratedSFSymbol(name: "person.2.fill", keywords: "people users group"),
        CuratedSFSymbol(name: "face.smiling.fill", keywords: "mood happy smile"),
        CuratedSFSymbol(name: "brain.head.profile", keywords: "mind focus think"),
        CuratedSFSymbol(name: "lock.fill", keywords: "security lock private"),
        CuratedSFSymbol(name: "key.fill", keywords: "security key password"),
        CuratedSFSymbol(name: "shield.fill", keywords: "security protect shield"),
        CuratedSFSymbol(name: "eye.slash.fill", keywords: "privacy hidden hide")
    ]

    static func matches(_ query: String) -> [CuratedSFSymbol] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return symbols }
        return symbols.filter { symbol in
            symbol.name.localizedCaseInsensitiveContains(trimmed)
                || symbol.keywords.localizedCaseInsensitiveContains(trimmed)
        }
    }
}

/// Searchable, curated SF Symbol picker sheet used by the node inspector.
struct SFSymbolPicker: View {
    @Binding var selection: String
    var title: String = "Choose Symbol"

    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var searchText = ""

    private var results: [CuratedSFSymbol] {
        SFSymbolCatalog.matches(searchText)
    }

    private var columns: [GridItem] {
        [GridItem(.adaptive(minimum: 88), spacing: 10)]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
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

                    if results.isEmpty {
                        ContentUnavailableView {
                            Label("No Symbols Found", systemImage: "magnifyingglass")
                        } description: {
                            Text("Try a name or keyword like weather, fitness, or chart.")
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 24)
                    } else {
                        LazyVGrid(columns: columns, spacing: 10) {
                            ForEach(results) { symbol in
                                symbolButton(symbol)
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

    private func symbolButton(_ symbol: CuratedSFSymbol) -> some View {
        let isSelected = selection == symbol.name
        return Button {
            selection = symbol.name
            dismiss()
        } label: {
            VStack(spacing: 6) {
                Image(systemName: symbol.name)
                    .font(.title3)
                    .frame(height: 26)
                Text(symbol.name)
                    .font(.caption2)
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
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
        .accessibilityLabel(Text(symbol.name))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
