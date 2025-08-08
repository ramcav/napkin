import SwiftUI

@main
struct NapkinApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var preferences = PreferencesStore.shared

    var body: some Scene {
        WindowGroup {
            AppView()
                .environmentObject(preferences)
        }
        .windowStyle(.hiddenTitleBar)

        Settings {
            SettingsView(preferences: preferences)
        }
    }
} 
