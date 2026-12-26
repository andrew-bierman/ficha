import SwiftUI
import FichaCore
import WidgetKit

struct GalleryView: View {
    @Bindable var store: FichaStore
    var onAdded: () -> Void

    @State private var addedToast: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 340), spacing: 20)], spacing: 20) {
                    ForEach(FichaPresets.all) { preset in
                        PresetCard(preset: preset) {
                            var copy = preset
                            copy.id = UUID()
                            copy.name = "\(preset.name) Copy"
                            store.upsert(copy)
                            WidgetCenter.shared.reloadAllTimelines()
                            addedToast = copy.name
                            onAdded()
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Preset Gallery")
            .overlay(alignment: .bottom) {
                if let addedToast {
                    Text("Added \"\(addedToast)\"")
                        .font(.footnote.weight(.semibold))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(.ultraThinMaterial, in: Capsule())
                        .padding(.bottom, 12)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
    }
}

private struct PresetCard: View {
    let preset: WidgetDocument
    let onUse: () -> Void

    @State private var sampleData: [String: Any] = [:]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(preset.name)
                        .font(.headline)
                    Text("\(preset.family.displayName) · Refresh \(preset.refreshMinutes)m")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button("Use Preset", action: onUse)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
            }

            HStack {
                Spacer()
                FichaDocumentView(document: preset, data: sampleData)
                    .frame(
                        width: min(preset.family.previewSize.width, 330),
                        height: min(preset.family.previewSize.height, 330)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .shadow(color: .black.opacity(0.18), radius: 10, y: 4)
                Spacer()
            }
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .task {
            sampleData = await FichaDataFetcher().fetchData(for: preset.dataSource)
        }
    }
}
