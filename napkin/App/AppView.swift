//
//  AppView.swift
//  shredder
//
//  Created by Ricardo Mendez Cavalieri on 9/8/25.
//

import SwiftUI

struct AppView: View {
    @EnvironmentObject var preferences: PreferencesStore
    @StateObject private var service = EphemeralNoteService()

    private var title: String {
        service.note.text.split(separator: "\n").first.map(String.init) ?? "Shredder"
    }

    var body: some View {
        ZStack {
            GradientBackgroundView()
            VStack(spacing: 14) {
                TopBarView(service: service, titleProvider: { title })
                editor
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 16)
        }
        .frame(minWidth: 680, minHeight: 460)
        .onAppear { service.applyDefaultDuration() }
        .onChange(of: preferences.defaultDurationSeconds) { _, _ in
            service.applyDefaultDuration()
        }
    }

    private var editor: some View {
        Group {
            TextEditor(text: $service.note.text)
                .font(.system(size: 16))
                .scrollContentBackground(.hidden)
                .padding(14)
                .background(editorBackground)
        }
    }

    @ViewBuilder private var editorBackground: some View {
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        if preferences.useGlassEffects {
            Color.clear.background(.ultraThinMaterial, in: shape)
        } else {
            Color.clear.background(.regularMaterial, in: shape)
        }
    }
}

#Preview {
    AppView().environmentObject(PreferencesStore())
}
