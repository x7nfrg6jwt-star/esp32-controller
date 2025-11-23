import SwiftUI

struct NowPlayingBarView: View {
    var effect: EffectDefinition?
    var progress: Double
    var speed: Double
    var next: () -> Void
    @EnvironmentObject private var lampViewModel: LampViewModel

    var body: some View {
        HStack {
            RingPreviewView(ledColors: lampViewModel.ledColors, size: 44, interaction: .constant(false), onTapLED: { _ in }, onPaint: { _,_ in }, onRotate: {_ in}, onPinch: {_ in})
                .frame(width: 60, height: 60)
            VStack(alignment: .leading) {
                Text(effect?.name ?? "")
                    .font(.headline)
                Text("Speed \(Int(speed * 100))%")
                    .font(.caption)
                    .opacity(0.7)
            }
            Spacer()
            Button(action: next) {
                Image(systemName: "forward.fill")
            }
            .buttonStyle(.plain)
        }
        .padding()
        .glassCardStyle(tint: lampViewModel.accentColor, glowStrength: lampViewModel.state.brightness)
    }
}
