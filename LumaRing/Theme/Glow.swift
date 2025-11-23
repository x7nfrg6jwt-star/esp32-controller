import SwiftUI

struct Glow: ViewModifier {
    var color: Color
    var radius: CGFloat
    var opacity: Double

    func body(content: Content) -> some View {
        content
            .shadow(color: color.opacity(opacity), radius: radius)
    }
}

extension View {
    func glow(color: Color, radius: CGFloat = 24, opacity: Double = 0.25) -> some View {
        modifier(Glow(color: color, radius: radius, opacity: opacity))
    }
}
