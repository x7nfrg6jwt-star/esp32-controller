import SwiftUI

struct BrightnessCard: View {
    @Binding var brightness: Double
    var onChange: (Double) -> Void

    var body: some View {
        GlassCard(tint: .white, glow: brightness) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Brightness")
                        .font(.title3.bold())
                    Spacer()
                    Button("Reading Mode") {
                        triggerReadingMode()
                    }
                    .buttonStyle(.borderless)
                }
                RadialSliderView(angleRange: 270, value: $brightness, onChange: { value in
                    onChange(value)
                }, onDoubleTapReadingMode: {
                    triggerReadingMode()
                })
                .frame(height: 220)
            }
        }
    }

    private func triggerReadingMode() {
        brightness = 0.75
        onChange(brightness)
        Haptics.medium()
    }
}
