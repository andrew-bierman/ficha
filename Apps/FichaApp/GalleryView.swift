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
            }

            HStack {
                Spacer()
                let size = clampedPreviewSize(for: preset.family)
                FichaDocumentView(document: preset, family: preset.family, data: sampleData, images: prefetchedImages)
                    .frame(width: size.width, height: size.height)
                    .background(preset.family.isAccessory ? Color.black.opacity(0.85) : Color.clear)
                    .clipShape(RoundedRectangle(cornerRadius: preset.family.previewCornerRadius, style: .continuous))
                    .shadow(color: .black.opacity(0.18), radius: 10, y: 4)
                Spacer()
            }
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .task {
            let payload = await FichaDataFetcher().fetchWidgetPayload(for: preset)
            sampleData = payload.data
            prefetchedImages = payload.images
        }
    }

    private func clampedPreviewSize(for family: WidgetFamilyKind) -> CGSize {
        let base = family.previewSize
        let maxWidth: CGFloat = 330
        guard base.width > maxWidth else { return base }
        let scale = maxWidth / base.width
        return CGSize(width: maxWidth, height: base.height * scale)
    }
}
