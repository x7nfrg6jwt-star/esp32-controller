import SwiftUI

struct RingPreviewView: View {
    var ledColors: [Color]
    var size: CGFloat = 320
    @Binding var interaction: Bool
    var onTapLED: (Int) -> Void
    var onPaint: (Int, Color) -> Void
    var onRotate: (Double) -> Void
    var onPinch: (Double) -> Void
    @ObservedObject private var parallax = ParallaxManager.shared
    @State private var sweepPhase: Double = 0

    var body: some View {
        Canvas { context, rect in
            let center = CGPoint(x: rect.midX + parallax.offset.width, y: rect.midY + parallax.offset.height)
            let radius = min(rect.width, rect.height)/2 - 16
            let ledCount = ledColors.count
            for i in 0..<ledCount {
                let angle = Double(i) / Double(ledCount) * 2 * Double.pi
                let point = CGPoint(x: center.x + CGFloat(cos(angle)) * radius, y: center.y + CGFloat(sin(angle)) * radius)
                let color = ledColors[i]
                drawLED(color: color, at: point, context: &context)
            }
            drawDiffuser(radius: radius, center: center, context: &context)
            drawSpecular(radius: radius, center: center, context: &context)
        }
        .frame(width: size, height: size)
        .drawingGroup()
        .gesture(tapGesture)
        .gesture(paintGesture)
        .gesture(rotationGesture)
        .gesture(pinchGesture)
        .onReceive(Timer.publish(every: 0.016, on: .main, in: .common).autoconnect()) { _ in
            withAnimation(Theme.animation) {
                sweepPhase = (sweepPhase + 0.002).truncatingRemainder(dividingBy: 1)
            }
        }
    }

    private func drawLED(color: Color, at point: CGPoint, context: inout GraphicsContext) {
        let core = Path(ellipseIn: CGRect(x: point.x-10, y: point.y-10, width: 20, height: 20))
        context.fill(core, with: .color(color))
        context.addFilter(.blur(radius: 16))
        context.fill(core, with: .color(color.opacity(0.6)))
        context.addFilter(.blur(radius: 32))
        context.fill(core, with: .color(color.opacity(0.25)))
        context.addFilter(.blur(radius: 60))
        context.fill(core, with: .color(color.opacity(0.1)))
    }

    private func drawDiffuser(radius: CGFloat, center: CGPoint, context: inout GraphicsContext) {
        let path = Path { path in
            path.addEllipse(in: CGRect(x: center.x - radius - 8, y: center.y - radius - 8, width: (radius+8)*2, height: (radius+8)*2))
        }
        context.stroke(path, with: .color(.white.opacity(0.08)), lineWidth: 12)
    }

    private func drawSpecular(radius: CGFloat, center: CGPoint, context: inout GraphicsContext) {
        let sweepAngle = sweepPhase * 2 * Double.pi
        let start = CGPoint(x: center.x + cos(sweepAngle) * radius, y: center.y + sin(sweepAngle) * radius)
        let end = CGPoint(x: center.x + cos(sweepAngle + 0.2) * radius, y: center.y + sin(sweepAngle + 0.2) * radius)
        let path = Path { p in
            p.move(to: start)
            p.addLine(to: end)
        }
        context.stroke(path, with: .color(.white.opacity(0.2)), lineWidth: 6)
    }

    private var tapGesture: some Gesture {
        TapGesture()
            .onEnded { value in
                interaction = true
                let idx = Int.random(in: 0..<ledColors.count)
                onTapLED(idx)
                Haptics.tickSoft()
            }
    }

    private var paintGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                interaction = true
                let angle = atan2(value.location.y - size/2, value.location.x - size/2)
                var hue = angle / (.pi * 2)
                if hue < 0 { hue += 1 }
                let idx = Int(hue * Double(ledColors.count)) % ledColors.count
                onPaint(idx, Color(hue: hue, saturation: 0.9, brightness: 1))
                Haptics.tickSoft()
            }
    }

    private var rotationGesture: some Gesture {
        RotationGesture()
            .onChanged { angle in
                onRotate(angle.degrees)
            }
    }

    private var pinchGesture: some Gesture {
        MagnificationGesture()
            .onChanged { scale in
                onPinch(scale)
            }
    }
}
