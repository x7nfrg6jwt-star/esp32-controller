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
                        brightness = 0.75
                        onChange(brightness)
                    }
                    .buttonStyle(.borderless)
                }
                RadialSliderView(angleRange: 270, value: $brightness) { value in
                    onChange(value)
                }
                .frame(height: 220)
            }
        }
    }
}
