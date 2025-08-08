import SwiftUI
import AppKit

struct SettingsView: View {
    @ObservedObject var preferences: PreferencesStore

    @State private var selectedSetting = false
    @State private var hours: Int = 0
    
    var body: some View {
        Form {
            Section {
                Picker("Gradient Style", selection: $preferences.gradientStyle) {
                    Text("Linear").tag(0)
                    Text("Radial").tag(1)
                    Text("Angular").tag(2)
                }
                ColorPicker("Start gradient", selection: $preferences.gradientStartColor)
                ColorPicker("End gradient", selection: $preferences.gradientEndColor)
                
            } header: { Text("Styling") }

            Section {
                HStack(spacing: 8) {
                    Text("Shred note every...")
                    Spacer()
                    Stepper {
                    } onIncrement: {
                        preferences.defaultDurationSeconds += 3600
                        hours += 1
                    } onDecrement: {
                        preferences.defaultDurationSeconds = max(1, preferences.defaultDurationSeconds - 3600)
                        hours = max(1, hours - 1)
                    }
                    Text("\(hours) hour\(hours == 1 ? "" : "s")")
                        .monospacedDigit()
                }
            } header: { Text("Shredding") }
            
            Section {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Snoozes are hardcoded to be 1 hour. Soon we will introduce minutes for this feature.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } header: {
                Text("Snooze amounts")
            }

            Section {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Currently, custom key bindings are not supported. Use Double-press Right Shift (under enter) to open.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } header: {
                Text("Key Binding")
            }
        }
        .formStyle(.grouped)
        .padding()
        .onAppear {
            hours = preferences.defaultDurationSeconds / 3600
        }
    }
}

#Preview { SettingsView(preferences: PreferencesStore()) } 
