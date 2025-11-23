import SwiftUI

struct GlassCardModifier: ViewModifier {
    var tint: Color
    var glowStrength: Double

    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial.opacity(0.14))
            .background(
                LinearGradient(colors: [Color.white.opacity(0.08), Color.white.opacity(0.02)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    .cornerRadius(Theme.cardCornerRadius)
            )
            .overlay(RoundedRectangle(cornerRadius: Theme.cardCornerRadius).stroke(Color.white.opacity(Theme.borderOpacity), lineWidth: 1))
            .cornerRadius(Theme.cardCornerRadius)
            .shadow(color: tint.opacity(0.18 * glowStrength), radius: Theme.glowBlur, x: 0, y: 0)
            .innerShadow(using: RoundedRectangle(cornerRadius: Theme.cardCornerRadius), color: Color.black.opacity(Theme.innerShadowOpacity), lineWidth: 2, offset: .init(width: 0, height: 1), blur: 8)
            .overlay(alignment: .topLeading) {
                LinearGradient(colors: [Color.white.opacity(0.18), .clear], startPoint: .topLeading, endPoint: .bottomTrailing)
                    .frame(height: 2)
                    .cornerRadius(1)
                    .padding(10)
                    .opacity(glowStrength)
            }
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cardCornerRadius)
                    .stroke(tint.opacity(0.2 * glowStrength), lineWidth: 4)
                    .blur(radius: 18)
                    .opacity(0.6)
            )
    }
}

extension View {
    func glassCardStyle(tint: Color, glowStrength: Double = 1) -> some View {
        modifier(GlassCardModifier(tint: tint, glowStrength: glowStrength))
    }

    func glassPillStyle(tint: Color, glowStrength: Double = 1) -> some View {
        self
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial.opacity(0.12))
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.white.opacity(0.1), lineWidth: 1))
            .cornerRadius(18)
            .shadow(color: tint.opacity(0.2 * glowStrength), radius: 14, x: 0, y: 0)
    }

    func paletteGlow(_ color: Color, strength: Double = 1) -> some View {
        shadow(color: color.opacity(0.22 * strength), radius: Theme.glowBlur, x: 0, y: 0)
    }
}

extension View {
    func innerShadow<S: Shape>(using shape: S, color: Color, lineWidth: CGFloat = 1, offset: CGSize = .zero, blur: CGFloat = 4) -> some View {
        return self
            .overlay(shape.stroke(color, lineWidth: lineWidth).offset(offset).blur(radius: blur))
            .mask(shape.fill(style: FillStyle(eoFill: true)))
    }
}
