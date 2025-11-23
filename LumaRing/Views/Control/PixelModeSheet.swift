import SwiftUI

struct PixelModeSheet: View {
    var colors: [Color]
    var onSelect: (Int) -> Void
    @State private var mirror: Bool = false

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Pixel Mode")
                    .font(.title2).bold()
                Spacer()
                Toggle("Mirror Paint", isOn: $mirror)
                    .labelsHidden()
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 6), spacing: 8) {
                ForEach(colors.indices, id: \.self) { idx in
                    Circle()
                        .fill(colors[idx])
                        .frame(height: 44)
                        .overlay(Circle().stroke(Color.white.opacity(0.2), lineWidth: 2))
                        .shadow(color: colors[idx].opacity(0.5), radius: 8)
                        .onTapGesture {
                            onSelect(idx)
                            if mirror { onSelect((idx + 12) % colors.count) }
                        }
                }
            }
            .padding(.vertical)
        }
        .padding()
        .glassCardStyle(tint: .white.opacity(0.3), glowStrength: 1)
    }
}
