import Foundation
import SwiftUI
import AppKit

final class PreferencesStore: ObservableObject {
    static let shared = PreferencesStore()

    @AppStorage("defaultDurationSeconds") var defaultDurationSeconds: Int = 3600
    @AppStorage("secureDeleteEnabled") var secureDeleteEnabled: Bool = false

    @AppStorage("gradientColorStart") private var gradientColorStartData: Data?
    @AppStorage("gradientColorEnd") private var gradientColorEndData: Data?
    @AppStorage("gradientStyle") var gradientStyle: Int = 0
    @AppStorage("useGlassEffects") var useGlassEffects: Bool = true

    @AppStorage("fallbackHotkeyKeyCode") var fallbackHotkeyKeyCode: Int = 45
    @AppStorage("fallbackHotkeyUseCommand") var fallbackHotkeyUseCommand: Bool = true
    @AppStorage("fallbackHotkeyUseOption") var fallbackHotkeyUseOption: Bool = true
    @AppStorage("fallbackHotkeyUseControl") var fallbackHotkeyUseControl: Bool = false
    @AppStorage("fallbackHotkeyUseShift") var fallbackHotkeyUseShift: Bool = false
    
    init() {
        let defaults = UserDefaults.standard
        if gradientColorStartData == nil {
            gradientColorStartData = PreferencesStore.encodeColor(PreferencesStore.randomColor())
        }
        if gradientColorEndData == nil {
            gradientColorEndData = PreferencesStore.encodeColor(PreferencesStore.randomColor())
        }
    }

    var gradientStartColor: Color {
        get {
            if let data = gradientColorStartData { return PreferencesStore.decodeColor(data) }
            return .blue
        }
        set { gradientColorStartData = PreferencesStore.encodeColor(newValue) }
    }
    
    var gradientEndColor: Color {
        get {
            if let data = gradientColorEndData { return PreferencesStore.decodeColor(data) }
            return .purple
        }
        set { gradientColorEndData = PreferencesStore.encodeColor(newValue) }
    }

    private static func randomColor() -> Color {
        let hue = Double.random(in: 0...1)
        let saturation = Double.random(in: 0.55...0.8)
        let brightness = Double.random(in: 0.8...0.95)
        return Color(hue: hue, saturation: saturation, brightness: brightness)
    }

    static func encodeColor(_ color: Color) -> Data {
        if let cg = color.cgColor, let ns = NSColor(cgColor: cg) {
            let components = [ns.redComponent, ns.greenComponent, ns.blueComponent, ns.alphaComponent]
            return (try? JSONEncoder().encode(components)) ?? Data()
        }
        return (try? JSONEncoder().encode([0.0, 0.0, 1.0, 1.0])) ?? Data()
    }

    static func decodeColor(_ data: Data) -> Color {
        guard let components = try? JSONDecoder().decode([CGFloat].self, from: data), components.count == 4 else { return .blue }
        return Color(NSColor(calibratedRed: components[0], green: components[1], blue: components[2], alpha: components[3]))
    }
}
