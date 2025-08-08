import SwiftUI

struct TopBarView: View {
    @ObservedObject var service: EphemeralNoteService
    @Environment(\.openSettings) private var openSettings
    
    let titleProvider: () -> String

    var body: some View {
        VStack(spacing: 10) {
            HStack{
                Text("napkin")
                    .font(.custom("Knewave", size:40))
                    .italic()
                    .foregroundStyle(.secondary)
                    .padding(.top, 6)
                    .padding(.leading)
                Spacer()
            }

            GlassContainer(cornerRadius: 18) {
                HStack(spacing: 12) {
                    timerPill
                    snoozeCapsule
                    Spacer()
                    settingsButton
                    shredButton
                }
            }
        }
        .padding(.top, 8)
    }

    private var timerPill: some View {
        Text(timeString(from: service.secondsRemaining))
            .font(.system(size: 20, weight: .semibold, design: .rounded))
            .monospacedDigit()
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(.thinMaterial, in: Capsule())
    }

    private var snoozeCapsule: some View {
        HStack {
            Button {
                service.snooze(by:60)
            } label: {
                Image(systemName:"plus")
            }
            
            Button {
                service.snooze(by:-60)
            } label: {
                Image(systemName:"minus")
            }
        }
    }

    private var settingsButton: some View {
        Button {
            openSettings()
        } label: {
            Label("Settings", systemImage: "gearshape")
        }
        .buttonStyle(.bordered)
    }

    private var shredButton: some View {
        Button(role: .destructive) {
            service.shredNow()
        } label: {
            Label("Shred", systemImage: "trash.fill")
        }
        .buttonStyle(.bordered)
        .tint(.red)
    }

    private func timeString(from seconds: Int) -> String {
        let h = seconds / 3600
        let m = (seconds % 3600) / 60
        let s = seconds % 60
        if h > 0 { return String(format: "%d:%02d:%02d", h, m, s) }
        return String(format: "%02d:%02d", m, s)
    }
}


func exampleTitle() -> String {
    "Example"
}

#Preview {
    TopBarView(
        service: EphemeralNoteService(),
        titleProvider:  exampleTitle
    )
    .environmentObject(PreferencesStore())
}
