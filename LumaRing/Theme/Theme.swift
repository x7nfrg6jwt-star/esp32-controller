import SwiftUI

struct Theme {
    static let cardCornerRadius: CGFloat = 28
    static let glowBlur: CGFloat = 18
    static let borderOpacity: CGFloat = 0.1
    static let innerShadowOpacity: CGFloat = 0.08
    static let defaultPadding: CGFloat = 20
    static let breathingMultiplier: CGFloat = 1.25
    static let animation = Animation.spring(response: 0.20, dampingFraction: 0.82, blendDuration: 0.12)
}

extension View {
    func breathingPadding(_ base: CGFloat = Theme.defaultPadding) -> some View {
        padding(base * Theme.breathingMultiplier)
    }
}
