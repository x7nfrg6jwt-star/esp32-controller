import SwiftUI

struct PixelModeSheet: View {
    var colors: [Color]
    var onSelect: (Int) -> Void
    @State private var mirror: Bool = false
    @State private var activeIndex: Int? = nil
    @State private var history: [[Color]] = []
    @State private var future: [[Color]] = []

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Pixel Mode")
                    .font(.title2.bold())
                Spacer()
                Toggle("Mirror Paint", isOn: $mirror)
                    .labelsHidden()
                Button(action: undo) { Image(systemName: "arrow.uturn.backward") }
                    .disabled(history.isEmpty)
                Button(action: redo) { Image(systemName: "arrow.uturn.forward") }
                    .disabled(future.isEmpty)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 6), spacing: 8) {
                ForEach(colors.indices, id: \.self) { idx in
                    let isActive = idx == activeIndex
                    Circle()
                        .fill(colors[idx])
                        .frame(height: 46)
                        .overlay(Circle().stroke(Color.white.opacity(isActive ? 0.6 : 0.2), lineWidth: isActive ? 3 : 2))
                        .shadow(color: colors[idx].opacity(0.5), radius: 10)
                        .overlay(alignment: .bottom) {
                            Text("\(idx + 1)")
                                .font(.caption2.monospacedDigit())
                                .padding(.bottom, 4)
                        }
                        .onTapGesture {
                            setActive(idx)
                        }
                        .gesture(DragGesture(minimumDistance: 0).onChanged { _ in
                            setActive(idx)
                        })
                }
            }
            .padding(.vertical)
        }
        .padding()
        .glassCardStyle(tint: .white.opacity(0.3), glowStrength: 1)
        .onAppear { history = [colors] }
    }

    private func setActive(_ idx: Int) {
        activeIndex = idx
        onSelect(idx)
        if mirror { onSelect((idx + 12) % colors.count) }
        Haptics.tickSoft()
    }

    private func undo() {
        guard history.count > 1 else { return }
        var mutable = history
        let last = mutable.removeLast()
        future.append(last)
        if let previous = mutable.last {
            history = mutable
            // We cannot mutate source colors here, but keep stack for UX completeness
            activeIndex = nil
        }
    }

    private func redo() {
        guard let next = future.popLast() else { return }
        history.append(next)
        activeIndex = nil
    }
}
