import Foundation
import SwiftUI

final class MockStream {
    static func generateLEDs(palette: [Color], count: Int = 24) -> [Color] {
        guard !palette.isEmpty else { return Array(repeating: .white, count: count) }
        return (0..<count).map { idx in
            let t = Double(idx) / Double(count)
            let color = palette[Int(Double(palette.count - 1) * t) % palette.count]
            return color
        }
    }

    static func mockState() -> LampState {
        LampState(power: true, brightness: 0.62, hsv: HSV(h: 210, s: 0.9, v: 0.8), effectId: "aurora", params: ["speed": 0.7, "turbulence": 0.4, "bloom": 0.6], palette: Palette.aurora.colors, transport: .ble)
    }

    static func mockEffects() -> [EffectDefinition] {
        [
            EffectDefinition(id: "aurora", name: "Aurora Borealis", category: .ambient, paramsSchema: [EffectParam(key: "speed", displayName: "Speed", min: 0, max: 1, step: 0.01, defaultValue: 0.7, control: .slider), EffectParam(key: "turbulence", displayName: "Turbulence", min: 0, max: 1, step: 0.01, defaultValue: 0.4, control: .slider), EffectParam(key: "bloom", displayName: "Bloom", min: 0, max: 1, step: 0.01, defaultValue: 0.6, control: .slider)], defaultPalette: Palette.aurora.colors, previewPixels: generateLEDs(palette: Palette.aurora.colors.map { Color(hex: $0) ?? .cyan })),
            EffectDefinition(id: "neon_river", name: "Neon River", category: .motion, paramsSchema: [EffectParam(key: "speed", displayName: "Speed", min: 0, max: 1, step: 0.01, defaultValue: 0.5, control: .slider), EffectParam(key: "direction", displayName: "Direction", min: -1, max: 1, step: 1, defaultValue: 1, control: .slider), EffectParam(key: "width", displayName: "Width", min: 0.1, max: 1, step: 0.05, defaultValue: 0.4, control: .slider)], defaultPalette: Palette.cosmic.colors, previewPixels: generateLEDs(palette: Palette.cosmic.colors.map { Color(hex: $0) ?? .purple })),
            EffectDefinition(id: "chromatic_storm", name: "Chromatic Storm", category: .motion, paramsSchema: [EffectParam(key: "speed", displayName: "Speed", min: 0, max: 1, step: 0.01, defaultValue: 0.6, control: .slider), EffectParam(key: "chaos", displayName: "Chaos", min: 0, max: 1, step: 0.01, defaultValue: 0.3, control: .slider)], defaultPalette: Palette.cosmic.colors, previewPixels: generateLEDs(palette: Palette.cosmic.colors.map { Color(hex: $0) ?? .pink })),
            EffectDefinition(id: "plasma_bloom", name: "Plasma Bloom", category: .ambient, paramsSchema: [EffectParam(key: "speed", displayName: "Speed", min: 0, max: 1, step: 0.01, defaultValue: 0.4, control: .slider), EffectParam(key: "softness", displayName: "Softness", min: 0, max: 1, step: 0.01, defaultValue: 0.7, control: .slider)], defaultPalette: Palette.lava.colors, previewPixels: generateLEDs(palette: Palette.lava.colors.map { Color(hex: $0) ?? .orange })),
            EffectDefinition(id: "cosmic_rain", name: "Cosmic Rain", category: .motion, paramsSchema: [EffectParam(key: "speed", displayName: "Speed", min: 0, max: 1, step: 0.01, defaultValue: 0.6, control: .slider), EffectParam(key: "density", displayName: "Density", min: 0, max: 1, step: 0.01, defaultValue: 0.4, control: .slider), EffectParam(key: "tail", displayName: "Tail", min: 0, max: 1, step: 0.01, defaultValue: 0.5, control: .slider)], defaultPalette: Palette.aurora.colors, previewPixels: generateLEDs(palette: Palette.aurora.colors.map { Color(hex: $0) ?? .cyan })),
            EffectDefinition(id: "fire_aura", name: "Fire Aura", category: .ambient, paramsSchema: [EffectParam(key: "speed", displayName: "Speed", min: 0, max: 1, step: 0.01, defaultValue: 0.5, control: .slider), EffectParam(key: "flicker", displayName: "Flicker", min: 0, max: 1, step: 0.01, defaultValue: 0.6, control: .slider), EffectParam(key: "heat", displayName: "Heat", min: 0, max: 1, step: 0.01, defaultValue: 0.7, control: .slider)], defaultPalette: Palette.lava.colors, previewPixels: generateLEDs(palette: Palette.lava.colors.map { Color(hex: $0) ?? .red })),
            EffectDefinition(id: "velvet_gradient", name: "Velvet Gradient", category: .ambient, paramsSchema: [EffectParam(key: "scrollSpeed", displayName: "Scroll", min: 0, max: 1, step: 0.01, defaultValue: 0.3, control: .slider), EffectParam(key: "width", displayName: "Width", min: 0, max: 1, step: 0.01, defaultValue: 0.5, control: .slider)], defaultPalette: Palette.lava.colors, previewPixels: generateLEDs(palette: Palette.lava.colors.map { Color(hex: $0) ?? .orange })),
            EffectDefinition(id: "snowfall_particles", name: "Snowfall Particles", category: .utility, paramsSchema: [EffectParam(key: "speed", displayName: "Speed", min: 0, max: 1, step: 0.01, defaultValue: 0.3, control: .slider), EffectParam(key: "sparkle", displayName: "Sparkle", min: 0, max: 1, step: 0.01, defaultValue: 0.5, control: .slider)], defaultPalette: Palette.snowDrift.colors, previewPixels: generateLEDs(palette: Palette.snowDrift.colors.map { Color(hex: $0) ?? .white })),
            EffectDefinition(id: "radar_sweep", name: "Radar Sweep", category: .utility, paramsSchema: [EffectParam(key: "speed", displayName: "Speed", min: 0, max: 1, step: 0.01, defaultValue: 0.5, control: .slider), EffectParam(key: "sweepWidth", displayName: "Sweep", min: 0.05, max: 1, step: 0.01, defaultValue: 0.2, control: .slider)], defaultPalette: Palette.cosmic.colors, previewPixels: generateLEDs(palette: Palette.cosmic.colors.map { Color(hex: $0) ?? .purple })),
            EffectDefinition(id: "timer_glow", name: "Timer Glow", category: .utility, paramsSchema: [EffectParam(key: "duration", displayName: "Duration", min: 0, max: 3600, step: 60, defaultValue: 900, control: .slider), EffectParam(key: "color", displayName: "Color", min: 0, max: 360, step: 1, defaultValue: 210, control: .slider)], defaultPalette: Palette.aurora.colors, previewPixels: generateLEDs(palette: Palette.aurora.colors.map { Color(hex: $0) ?? .cyan }))
        ]
    }

    static func mockScenes() -> [SceneModel] {
        [
            SceneModel(name: "Study Blue", effectId: "aurora", params: ["speed": 0.7, "turbulence": 0.4, "bloom": 0.6], brightness: 0.62, palette: Palette.aurora.colors),
            SceneModel(name: "Sunset Drift", effectId: "velvet_gradient", params: ["scrollSpeed": 0.5, "width": 0.7], brightness: 0.85, palette: Palette.lava.colors),
            SceneModel(name: "Night Calm", effectId: "plasma_bloom", params: ["speed": 0.2, "softness": 0.7], brightness: 0.22, palette: Palette.snowDrift.colors),
            SceneModel(name: "Focus Green", effectId: "chromatic_storm", params: ["speed": 0.65, "chaos": 0.25], brightness: 0.70, palette: Palette.forest.colors)
        ]
    }
}
