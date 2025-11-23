import SwiftUI

struct ParamSlider: View {
    var title: String
    @Binding var value: Double
    var range: ClosedRange<Double>
    var tint: Color
    var onChange: (Double) -> Void

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text(title)
                    .font(.caption)
                Spacer()
                Text(String(format: "%.2f", value))
                    .font(.caption.monospacedDigit())
                    .opacity(0.7)
            }
            Slider(value: $value, in: range) { _ in
                onChange(value)
            }
            .tint(tint)
        }
        .padding(.vertical, 6)
    }
}
