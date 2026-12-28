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
    /// Shared document selection between My Widgets, Gallery Customize, and the Customizer tab.
    @State private var activeWidgetID: UUID?

    enum AppTab: Hashable {
        case gallery
        case myWidgets
        case customizer
        case settings
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            GalleryView(
                store: store,
                onAdded: { document in
                    activeWidgetID = document.id
                    selectedTab = .myWidgets
                },
                onCustomize: { document in
                    activeWidgetID = document.id
                    selectedTab = .customizer
                }
            )
            .tabItem {
                Label("Gallery", systemImage: "square.grid.2x2.fill")
            }
            .tag(AppTab.gallery)

            MyWidgetsView(store: store, selectedID: $activeWidgetID)
                .tabItem {
                    Label("My Widgets", systemImage: "rectangle.stack.fill")
                }
                .tag(AppTab.myWidgets)

            if let customizerDocument {
                NavigationStack {
                    // `.id` rebuilds the editor when the selected document changes; its draft state is seeded once in `init`.
                    WidgetEditorView(store: store, document: customizerDocument)
                        .id(customizerDocument.id)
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
        .onAppear {
            if activeWidgetID == nil {
                activeWidgetID = store.documents.first?.id
            }
        }
    }

    /// The document chosen from Gallery's Customize action or My Widgets selection, falling back to
    /// the first saved widget so the Customizer tab always has something to edit.
    private var customizerDocument: WidgetDocument? {
        if let activeWidgetID, let selected = store.document(id: activeWidgetID) {
            return selected
        }
        return store.documents.first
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
