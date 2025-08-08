import SwiftUI

struct GlassContainer<Content: View>: View {
    let cornerRadius: CGFloat
    let content: () -> Content
    @EnvironmentObject var preferences: PreferencesStore

    init(cornerRadius: CGFloat = 14, @ViewBuilder content: @escaping () -> Content) {
        self.cornerRadius = cornerRadius
        self.content = content
    }

    var body: some View {
        content()
            .padding(12)
            .background(backgroundView)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(.white.opacity(0.15), lineWidth: 1)
            )
    }

    @ViewBuilder private var backgroundView: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        if preferences.useGlassEffects {
            Color.clear.background(.ultraThinMaterial, in: shape)
        } else {
            Color.clear.background(.regularMaterial, in: shape)
        }
    }
} 