import SwiftUI

struct RadialSliderView: View {
    var angleRange: Double = 270
    @Binding var value: Double
    var onChange: (Double) -> Void
    var onDoubleTapReadingMode: (() -> Void)? = nil

    var body: some View {
        GeometryReader { proxy in
            let size = min(proxy.size.width, proxy.size.height)
            let radius = size / 2
            ZStack {
                Circle()
                    .trim(from: 0, to: angleRange/360)
                    .stroke(Color.white.opacity(0.12), style: StrokeStyle(lineWidth: 18, lineCap: .round))
                    .rotationEffect(.degrees(135))
                Circle()
                    .trim(from: 0, to: value * angleRange / 360)
                    .stroke(AngularGradient(gradient: Gradient(colors: [.white.opacity(0.7), Color.white.opacity(0.2)]), center: .center), style: StrokeStyle(lineWidth: 18, lineCap: .round))
                    .rotationEffect(.degrees(135))
                let angle = angleRange * value - angleRange/2 + 135
                Circle()
                    .fill(Color.white.opacity(0.95))
                    .frame(width: 30, height: 30)
                    .shadow(color: .white.opacity(0.65), radius: 12)
                    .overlay(
                        Circle()
                            .strokeBorder(Color.white.opacity(0.4), lineWidth: 2)
                            .blur(radius: 1)
                    )
                    .offset(x: cos(CGFloat(angle) * .pi / 180) * (radius - 18), y: sin(CGFloat(angle) * .pi / 180) * (radius - 18))
                    .animation(Theme.animation, value: value)
            }
            .gesture(DragGesture(minimumDistance: 0).onChanged { gesture in
                let vector = CGVector(dx: gesture.location.x - radius, dy: gesture.location.y - radius)
                var angle = atan2(vector.dy, vector.dx) * 180 / .pi
                angle = angle < -135 ? angle + 360 : angle
                let normalized = (angle + 135) / angleRange
                let clamped = max(0, min(1, Double(normalized)))
                let previous = value
                value = clamped
                onChange(value)
                let prevDetent = Int(previous * 100) / 10
                let currentDetent = Int(value * 100) / 10
                if prevDetent != currentDetent { Haptics.tickSoft() }
            })
            .simultaneousGesture(TapGesture(count: 2).onEnded {
                onDoubleTapReadingMode?()
                Haptics.medium()
            })
        }
    }
}
