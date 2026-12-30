import SwiftUI
import FichaCore
import WidgetKit

@main
struct FichaApp: App {
    @State private var store = FichaStore()
    @State private var requestedTab: ContentView.AppTab?

    var body: some Scene {
        WindowGroup {
            ContentView(store: store, requestedTab: $requestedTab)
                #if os(macOS)
                .frame(minWidth: 720, minHeight: 520)
                #endif
        }
        #if os(macOS)
        .defaultSize(width: 1100, height: 760)
        #endif
        .commands {
            CommandMenu("Ficha") {
                Button("Preset Gallery", systemImage: "square.grid.2x2.fill") {
                    requestedTab = .gallery
                }
                .keyboardShortcut("1", modifiers: [.command, .shift])

                Button("My Widgets", systemImage: "rectangle.stack.fill") {
                    requestedTab = .myWidgets
                }
                .keyboardShortcut("2", modifiers: [.command, .shift])

                Button("Customizer", systemImage: "slider.horizontal.3") {
                    requestedTab = .customizer
                }
                .keyboardShortcut("3", modifiers: [.command, .shift])

                Button("Settings", systemImage: "gearshape.fill") {
                    requestedTab = .settings
                }
                .keyboardShortcut("4", modifiers: [.command, .shift])

                Divider()

                Button("Reload All Widgets", systemImage: "arrow.clockwise") {
                    WidgetCenter.shared.reloadAllTimelines()
                }
                .keyboardShortcut("r", modifiers: [.command, .option])

                Button("Restore Default Presets", systemImage: "arrow.counterclockwise") {
                    store.restorePresets()
                    WidgetCenter.shared.reloadAllTimelines()
                }
            }
        }
    }
}

struct ContentView: View {
    @Bindable var store: FichaStore
    @Binding private var requestedTab: AppTab?
    @Environment(\.openURL) private var openURL
    private let screenshotConfig: FichaScreenshotConfig
    @State private var selectedTab: AppTab
    /// Shared document selection between My Widgets, Gallery Customize, and the Customizer tab.
    @State private var activeWidgetID: UUID?
    /// The widgets whose Customizer and My Widgets drafts differ from the saved copy.
    @State private var unsavedCustomizerID: UUID?
    @State private var unsavedDetailID: UUID?
    @State private var deepLinkPrompt: DeepLinkPrompt?

    /// A widget tap that needs the user's say-so before it takes effect.
    private enum DeepLinkPrompt {
        case openURL(URL)
        case discardEdits(opening: UUID, editor: AppTab)
    }

    enum AppTab: Hashable {
        case gallery
        case myWidgets
        case customizer
        case settings
    }

    init(
        store: FichaStore,
        screenshotConfig: FichaScreenshotConfig = .current,
        requestedTab: Binding<AppTab?> = .constant(nil)
    ) {
        self.store = store
        self._requestedTab = requestedTab
        self.screenshotConfig = screenshotConfig
        let initialTab: AppTab
        switch screenshotConfig.initialTab {
        case .gallery: initialTab = .gallery
        case .widgets: initialTab = .myWidgets
        case .builder: initialTab = .customizer
        case nil: initialTab = .gallery
        }
        self._selectedTab = State(initialValue: initialTab)
        let matched = screenshotConfig.matchingDocument(in: store.documents) ?? store.documents.first
        self._activeWidgetID = State(initialValue: screenshotConfig.showsWidgetList ? nil : matched?.id)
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

            MyWidgetsView(store: store, selectedID: $activeWidgetID) { id, hasUnsavedChanges in
                unsavedDetailID = hasUnsavedChanges ? id : nil
            }
                .tabItem {
                    Label("My Widgets", systemImage: "rectangle.stack.fill")
                }
                .tag(AppTab.myWidgets)

            NavigationStack {
                if let customizerDocument {
                    // `.id` rebuilds the editor when the selected document changes; its draft state is seeded once in `init`.
                    WidgetEditorView(store: store, document: customizerDocument) { hasUnsavedChanges in
                        unsavedCustomizerID = hasUnsavedChanges ? customizerDocument.id : nil
                    }
                        .id(customizerDocument.id)
                } else {
                    ContentUnavailableView {
                        Label("No Widget to Customize", systemImage: "slider.horizontal.3")
                    } description: {
                        Text("Create a widget in My Widgets or pick a preset from the Gallery.")
                    } actions: {
                        Button("Browse Gallery", systemImage: "square.grid.2x2") {
                            selectedTab = .gallery
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
            .tabItem {
                Label("Customizer", systemImage: "slider.horizontal.3")
            }
            .tag(AppTab.customizer)

            SettingsView(store: store)
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(AppTab.settings)
        }
        .sidebarAdaptableTabViewStyle()
        .preferredColorScheme(screenshotColorScheme)
        .onAppear {
            #if os(macOS)
            if screenshotConfig.isEnabled {
                // Mac App Store screenshot size; see scripts/capture-mac-screenshots.sh.
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    NSApp.activate()
                    NSApp.windows.first?.setFrame(NSRect(x: 0, y: 0, width: 1440, height: 900), display: true)
                }
            }
            #endif
            if activeWidgetID == nil, !screenshotConfig.showsWidgetList {
                activeWidgetID = screenshotConfig.matchingDocument(in: store.documents)?.id
                    ?? store.documents.first?.id
            }
        }
        .onChange(of: requestedTab) { _, target in
            guard let target else { return }
            selectedTab = target
            requestedTab = nil
        }
        .onOpenURL { handleDeepLink($0) }
        .alert(
            deepLinkPromptTitle,
            isPresented: Binding(get: { deepLinkPrompt != nil }, set: { if !$0 { deepLinkPrompt = nil } }),
            presenting: deepLinkPrompt
        ) { prompt in
            switch prompt {
            case .openURL(let destination):
                Button("Open") { openURL(destination) }
                Button("Cancel", role: .cancel) {}
            case .discardEdits(let id, let editor):
                Button("Discard Changes", role: .destructive) { edit(id) }
                Button("Keep Editing", role: .cancel) { selectedTab = editor }
            }
        } message: { prompt in
            switch prompt {
            case .openURL(let destination):
                Text(String(destination.absoluteString.prefix(200)))
            case .discardEdits:
                Text("Opening the tapped widget discards your unsaved edits.")
            }
        }
        #if os(macOS)
        // Route widget taps to the existing window instead of opening a new one per tap.
        .handlesExternalEvents(preferring: ["*"], allowing: ["*"])
        #endif
    }

    /// Handles `widgetURL` and `Link` taps, which WidgetKit always delivers to the containing app.
    private func handleDeepLink(_ url: URL) {
        switch FichaDeepLink.route(url) {
        case .editWidget(let id):
            // The widget may show an unsaved fallback preset, or a document that has since been deleted.
            guard store.document(id: id) != nil else {
                selectedTab = .gallery
                return
            }
            // Changing the selection rebuilds both editors, which would drop their drafts.
            if let editor = editorLosingDraft(opening: id) {
                deepLinkPrompt = .discardEdits(opening: id, editor: editor)
            } else {
                edit(id)
            }
        case .tab(let tab):
            switch tab {
            case .gallery: selectedTab = .gallery
            case .myWidgets: selectedTab = .myWidgets
            case .customizer: selectedTab = .customizer
            case .settings: selectedTab = .settings
            }
        case .external(let destination):
            if FichaDeepLink.requiresConfirmation(destination) {
                deepLinkPrompt = .openURL(destination)
            } else {
                openURL(destination)
            }
        case .ignore:
            break
        }
    }

    /// The tab whose unsaved draft would be lost by opening the widget with `id`.
    private func editorLosingDraft(opening id: UUID) -> AppTab? {
        if let unsavedCustomizerID, unsavedCustomizerID == customizerDocument?.id, unsavedCustomizerID != id {
            return .customizer
        }
        if let unsavedDetailID, unsavedDetailID == activeWidgetID, unsavedDetailID != id {
            return .myWidgets
        }
        return nil
    }

    private func edit(_ id: UUID) {
        activeWidgetID = id
        selectedTab = .customizer
    }

    private var deepLinkPromptTitle: String {
        switch deepLinkPrompt {
        case .discardEdits: "Discard unsaved changes?"
        case .openURL, nil: "Open this link?"
        }
    }

    private var screenshotColorScheme: ColorScheme? {
        switch screenshotConfig.appearance {
        case .light: .light
        case .dark: .dark
        case nil: nil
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
