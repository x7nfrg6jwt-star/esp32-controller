import SwiftUI

struct ColorCard: View {
    @Binding var hsv: HSV
    var palettes: [Palette]
    var onChange: (HSV) -> Void
    var onPalette: (Palette) -> Void
    @State private var paletteLock: Bool = true

    var body: some View {
        GlassCard(tint: Color.from(hsv: hsv), glow: hsv.v) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Color")
                        .font(.title3.bold())
                    Spacer()
                    Toggle("Palette Lock", isOn: $paletteLock)
                        .labelsHidden()
                        .toggleStyle(SwitchToggleStyle(tint: Color.from(hsv: hsv)))
                }
                ColorWheelView(hsv: $hsv, onChange: onChange)
                    .frame(maxWidth: .infinity)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(palettes) { palette in
                            RoundedRectangle(cornerRadius: 16)
                                .fill(LinearGradient(colors: palette.colors.compactMap { Color(hex: $0) }, startPoint: .leading, endPoint: .trailing))
                                .frame(width: 80, height: 36)
                                .overlay(Text(palette.name).font(.caption2).bold().shadow(radius: 4))
                                .onTapGesture {
                                    onPalette(palette)
                                }
                        }
                    }
                }
            }
        }
    }
}
