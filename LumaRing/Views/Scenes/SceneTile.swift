import SwiftUI

struct SceneTile: View {
    var scene: SceneModel
    var onTap: () -> Void
    @EnvironmentObject private var lampViewModel: LampViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            RingPreviewView(ledColors: MockStream.generateLEDs(palette: scene.palette.compactMap { Color(hex: $0) }), size: 90, interaction: .constant(false), onTapLED: { _ in }, onPaint: { _,_ in }, onRotate: {_ in}, onPinch: {_ in})
            Text(scene.name)
                .font(.headline)
            Text(scene.lastUsed, style: .time)
                .font(.caption)
                .opacity(0.7)
        }
        .padding()
        .glassCardStyle(tint: lampViewModel.accentColor, glowStrength: lampViewModel.state.brightness)
        .onTapGesture { onTap(); Haptics.tickHeavy() }
    }
}
