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
    @State private var highlightedLED: Int? = nil
    @State private var rippleScale: CGFloat = 0.8
    @State private var rippleOpacity: Double = 0.0

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            let center = CGPoint(x: side / 2 + parallax.offset.width, y: side / 2 + parallax.offset.height)
            Canvas { context, rect in
                let radius = min(rect.width, rect.height)/2 - 16
                let ledCount = ledColors.count
                for i in 0..<ledCount {
                    let angle = Double(i) / Double(ledCount) * 2 * Double.pi
                    let point = CGPoint(x: center.x + CGFloat(cos(angle)) * radius, y: center.y + CGFloat(sin(angle)) * radius)
                    let color = ledColors[i]
                    drawLED(color: color, at: point, context: &context, isHighlighted: highlightedLED == i)
                }
                drawDiffuser(radius: radius, center: center, context: &context)
                drawSpecular(radius: radius, center: center, context: &context)
            }
            .frame(width: side, height: side)
            .drawingGroup()
            .overlay(rippleOverlay(for: proxy.size))
            .contentShape(Rectangle())
            .gesture(pinchGesture)
            .simultaneousGesture(rotationGesture)
            .simultaneousGesture(paintGesture(size: side))
            .simultaneousGesture(tapGesture(size: side))
            .onReceive(Timer.publish(every: 0.016, on: .main, in: .common).autoconnect()) { _ in
                withAnimation(Theme.animation) {
                    sweepPhase = (sweepPhase + 0.002).truncatingRemainder(dividingBy: 1)
                }
            }
        }
        .frame(width: size, height: size)
    }

    private func drawLED(color: Color, at point: CGPoint, context: inout GraphicsContext, isHighlighted: Bool) {
        let core = Path(ellipseIn: CGRect(x: point.x-10, y: point.y-10, width: 20, height: 20))
        context.fill(core, with: .color(color))

        context.drawLayer { layer in
            layer.addFilter(.blur(radius: 16))
            layer.fill(core, with: .color(color.opacity(0.6)))
        }
        context.drawLayer { layer in
            layer.addFilter(.blur(radius: 32))
            layer.fill(core, with: .color(color.opacity(0.25)))
        }
        context.drawLayer { layer in
            layer.addFilter(.blur(radius: 60))
            layer.fill(core, with: .color(color.opacity(0.1)))
        }

        if isHighlighted {
            let halo = Path(ellipseIn: CGRect(x: point.x-16, y: point.y-16, width: 32, height: 32))
            context.addFilter(.blur(radius: 24))
            context.stroke(halo, with: .color(color.opacity(0.65)), lineWidth: 3)
        }
    }

    private func drawDiffuser(radius: CGFloat, center: CGPoint, context: inout GraphicsContext) {
        let path = Path { path in
            path.addEllipse(in: CGRect(x: center.x - radius - 8, y: center.y - radius - 8, width: (radius+8)*2, height: (radius+8)*2))
        }
        context.stroke(path, with: .color(.white.opacity(0.08)), lineWidth: 12)
        context.addFilter(.blur(radius: 6))
        context.fill(path, with: .color(.white.opacity(0.05)))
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
        context.addFilter(.blur(radius: 12))
        context.stroke(path, with: .color(.white.opacity(0.12)), lineWidth: 10)
    }

    private func rippleOverlay(for size: CGSize) -> some View {
        let minSide = min(size.width, size.height)
        return Circle()
            .stroke(Color.white.opacity(rippleOpacity), lineWidth: 3)
            .frame(width: minSide * rippleScale, height: minSide * rippleScale)
            .animation(.spring(response: 0.4, dampingFraction: 0.82), value: rippleScale)
            .animation(.spring(response: 0.4, dampingFraction: 0.82), value: rippleOpacity)
    }

    private func index(for location: CGPoint, in side: CGFloat) -> Int {
        let center = CGPoint(x: side/2, y: side/2)
        let vector = CGVector(dx: location.x - center.x, dy: location.y - center.y)
        var angle = atan2(vector.dy, vector.dx)
        if angle < 0 { angle += 2 * .pi }
        let normalized = angle / (2 * .pi)
        return Int(round(normalized * Double(ledColors.count))) % max(ledColors.count, 1)
    }

    private func paintGesture(size: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { gesture in
                interaction = true
                let idx = index(for: gesture.location, in: size)
                highlightedLED = idx
                let angle = atan2(gesture.location.y - size/2, gesture.location.x - size/2)
                var hue = angle / (.pi * 2)
                if hue < 0 { hue += 1 }
                let color = Color(hue: hue, saturation: 0.9, brightness: 1)
                onPaint(idx, color)
                Haptics.tickSoft()
            }
            .onEnded { gesture in
                let tapDistance = hypot(gesture.translation.width, gesture.translation.height)
                if tapDistance < 6 { return }
            }
    }

    private func tapGesture(size: CGFloat) -> some Gesture {
        SpatialTapGesture()
            .onEnded { value in
                interaction = true
                let idx = index(for: value.location, in: size)
                highlightedLED = idx
                animateRipple()
                onTapLED(idx)
                Haptics.thumpSoft()
            }
    }

    private var rotationGesture: some Gesture {
        RotationGesture()
            .onChanged { angle in
                onRotate(angle.degrees)
            }
            .onEnded { angle in
                withAnimation(.spring(response: 0.25, dampingFraction: 0.82)) {
                    highlightedLED = nil
                }
                Haptics.medium()
            }
    }

    private var pinchGesture: some Gesture {
        MagnificationGesture()
            .onChanged { scale in
                onPinch(scale)
                if scale > 1.05 { animateRipple() }
            }
    }

    private func animateRipple() {
        rippleScale = 0.7
        rippleOpacity = 0.4
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            rippleScale = 1.1
            rippleOpacity = 0.0
        }
    }
}
