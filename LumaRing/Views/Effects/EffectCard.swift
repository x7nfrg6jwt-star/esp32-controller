import SwiftUI

struct EffectCard: View {
    var effect: EffectDefinition
    var onTap: () -> Void
    var onLongPress: () -> Void
    @EnvironmentObject private var lampViewModel: LampViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            RingPreviewView(ledColors: effect.previewPixels, size: 120, interaction: .constant(false), onTapLED: { _ in }, onPaint: { _,_ in }, onRotate: {_ in}, onPinch: {_ in})
            Text(effect.name)
                .font(.headline)
            Text(effect.category.rawValue)
                .font(.caption)
                .opacity(0.7)
        }
        .padding()
        .glassCardStyle(tint: lampViewModel.accentColor, glowStrength: lampViewModel.state.brightness)
        .onTapGesture { onTap() }
        .onLongPressGesture { onLongPress() }
    }
}
