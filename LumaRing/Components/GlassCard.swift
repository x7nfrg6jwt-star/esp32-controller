import SwiftUI

struct GlassCard<Content: View>: View {
    var tint: Color
    var glow: Double
    var content: () -> Content

    init(tint: Color, glow: Double = 1, @ViewBuilder content: @escaping () -> Content) {
        self.tint = tint
        self.glow = glow
        self.content = content
    }

    var body: some View {
        content()
            .padding()
            .glassCardStyle(tint: tint, glowStrength: glow)
    }
}
