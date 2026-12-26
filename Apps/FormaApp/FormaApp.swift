import SwiftUI
import FormaCore

@main
struct FormaApp: App {
    @State private var store = FormaStore()

    var body: some Scene {
        WindowGroup {
            ContentView(store: store)
        }
    }
}

struct ContentView: View {
    @Bindable var store: FormaStore
    @State private var selectedTab: AppTab = .gallery

    enum AppTab: Hashable {
        case gallery
        case myWidgets
        case customizer
        case settings
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            GalleryView(store: store) {
                selectedTab = .myWidgets
            }
            .tabItem {
                Label("Gallery", systemImage: "square.grid.2x2.fill")
            }
            .tag(AppTab.gallery)

            MyWidgetsView(store: store)
                .tabItem {
                    Label("My Widgets", systemImage: "rectangle.stack.fill")
                }
                .tag(AppTab.myWidgets)

            if let first = store.documents.first {
                NavigationStack {
                    WidgetEditorView(store: store, document: first)
                }
                .tabItem {
                    Label("Customizer", systemImage: "slider.horizontal.3")
                }
                .tag(AppTab.customizer)
            }

            SettingsView(store: store)
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(AppTab.settings)
        }
    }
}
