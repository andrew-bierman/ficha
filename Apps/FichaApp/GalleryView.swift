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
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 300), spacing: 20)], spacing: 20) {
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
            .frame(maxWidth: 1400)
            .frame(maxWidth: .infinity)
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
                        .accessibilityAddTraits(.isStaticText)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: addedToast)
            .task(id: addedToast) {
                // The toast previously stayed on screen forever; dismiss it after a short delay.
                guard let current = addedToast else { return }
                AccessibilityNotification.Announcement("Added \(current)").post()
                try? await Task.sleep(for: .seconds(2.5))
                if !Task.isCancelled { addedToast = nil }
            }
        }
    }
}

private struct PresetCard: View {
    let preset: WidgetDocument
    let onUse: () -> Void

    @State private var sampleData: [String: Any] = [:]
    @State private var prefetchedImages: [String: Data] = [:]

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
                    .accessibilityLabel(Text("Use \(preset.name) preset"))
            }

            WidgetPreviewFrame(
                document: preset,
                family: preset.family,
                data: sampleData,
                images: prefetchedImages
            )
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .task {
            let payload = await FichaDataFetcher().fetchWidgetPayload(for: preset)
            sampleData = payload.data
            prefetchedImages = payload.images
        }
    }
}
