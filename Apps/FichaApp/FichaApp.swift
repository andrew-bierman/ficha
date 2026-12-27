import SwiftUI
import FichaCore

@main
struct FichaApp: App {
    @State private var store = FichaStore()

    var body: some Scene {
        WindowGroup {
            ContentView(store: store)
                #if os(macOS)
                .frame(minWidth: 720, minHeight: 520)
                #endif
        }
        #if os(macOS)
        .defaultSize(width: 1100, height: 760)
        #endif
    }
}

struct ContentView: View {
    @Bindable var store: FichaStore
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
                    // `.id` rebuilds the editor when the first document changes; its draft state is seeded once in `init`.
                    WidgetEditorView(store: store, document: first)
                        .id(first.id)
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
        .sidebarAdaptableTabViewStyle()
    }
}

extension View {
    @ViewBuilder
    func formPresentationSizing() -> some View {
        if #available(iOS 18.0, macOS 15.0, *) {
            self.presentationSizing(.form)
        } else {
            self
        }
    }

    @ViewBuilder
    func sidebarAdaptableTabViewStyle() -> some View {
        #if os(iOS) && compiler(>=6.4)
        if #available(iOS 27.0, *) {
            self
                .tabViewStyle(.sidebarAdaptable)
                .defaultTabBarPlacement(.sidebar)
        } else if #available(iOS 18.0, *) {
            self.tabViewStyle(.sidebarAdaptable)
        } else {
            self
        }
        #else
        if #available(iOS 18.0, macOS 15.0, *) {
            self.tabViewStyle(.sidebarAdaptable)
        } else {
            self
        }
        #endif
    }

    @ViewBuilder
    func duoPrefersToolbarItemsCompression() -> some View {
        #if os(iOS) && compiler(>=6.4)
        if #available(iOS 27.1, *) {
            self.toolbarVerticalCompressionBehavior(.prefersToolbarItems)
        } else {
            self
        }
        #else
        self
        #endif
    }

    @ViewBuilder
    func duoDisableVerticalToolbar() -> some View {
        #if os(iOS) && compiler(>=6.4)
        if #available(iOS 27.1, *) {
            self.toolbarVerticalBehavior(.disabled)
        } else {
            self
        }
        #else
        self
        #endif
    }
}
