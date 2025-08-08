import SwiftUI

struct GradientBackgroundView: View {
    @EnvironmentObject var preferences: PreferencesStore

    var body: some View {
        Group {
            switch preferences.gradientStyle {
            case 1:
                RadialGradient(colors: [preferences.gradientStartColor.opacity(0.6), preferences.gradientEndColor.opacity(0.6)], center: .center, startRadius: 80, endRadius: 900)
            case 2:
                AngularGradient(colors: [preferences.gradientStartColor.opacity(0.6), preferences.gradientEndColor.opacity(0.6)], center: .center)
            default:
                LinearGradient(
                    gradient: Gradient(colors: [preferences.gradientStartColor.opacity(0.55), preferences.gradientEndColor.opacity(0.55)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
        }
        .ignoresSafeArea()
    }
} 