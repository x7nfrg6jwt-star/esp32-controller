import SwiftUI

struct RadialSliderView: View {
    var angleRange: Double = 270
    @Binding var value: Double
    var onChange: (Double) -> Void

    var body: some View {
        GeometryReader { proxy in
            let size = min(proxy.size.width, proxy.size.height)
            let radius = size / 2
            ZStack {
                Circle()
                    .trim(from: 0, to: angleRange/360)
                    .stroke(Color.white.opacity(0.15), style: StrokeStyle(lineWidth: 18, lineCap: .round))
                    .rotationEffect(.degrees(135))
                Circle()
                    .trim(from: 0, to: value * angleRange / 360)
                    .stroke(Color.white.opacity(0.6), style: StrokeStyle(lineWidth: 18, lineCap: .round))
                    .rotationEffect(.degrees(135))
                let angle = angleRange * value - angleRange/2 + 135
                Circle()
                    .fill(Color.white.opacity(0.9))
                    .frame(width: 28, height: 28)
                    .offset(x: cos(CGFloat(angle) * .pi / 180) * (radius - 18), y: sin(CGFloat(angle) * .pi / 180) * (radius - 18))
                    .shadow(color: .white.opacity(0.6), radius: 10)
            }
            .gesture(DragGesture(minimumDistance: 0).onChanged { gesture in
                let vector = CGVector(dx: gesture.location.x - radius, dy: gesture.location.y - radius)
                var angle = atan2(vector.dy, vector.dx) * 180 / .pi
                angle = angle < -135 ? angle + 360 : angle
                let normalized = (angle + 135) / angleRange
                value = max(0, min(1, Double(normalized)))
                onChange(value)
                if Int(value * 100) % 10 == 0 { Haptics.tickSoft() }
            })
        }
    }
}
