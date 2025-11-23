import SwiftUI

struct ColorWheelView: View {
    @Binding var hsv: HSV
    var onChange: (HSV) -> Void
    @State private var showTemperature = false
    @State private var tempValue: Double = 0.5

    private let magnetAngles: [Double] = [0, 120, 240]

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                wheelGradient
                    .mask(Circle().strokeBorder(lineWidth: 42))
                saturationOverlay
                puck
            }
            .frame(width: 240, height: 240)
            .gesture(dragGesture)
            .accessibilityElement()
            .accessibilityLabel("Hue and saturation wheel")
            .accessibilityValue("Hue \(Int(hsv.h)) degrees, saturation \(Int(hsv.s * 100)) percent")

            HStack(spacing: 10) {
                Toggle("Temp", isOn: $showTemperature)
                    .toggleStyle(SwitchToggleStyle(tint: Color.from(hsv: hsv)))
                    .font(.caption)
                Slider(value: $hsv.v) { } minimumValueLabel: { Image(systemName: "sun.max.fill") } maximumValueLabel: { Image(systemName: "sun.max") }
                    .tint(Color.from(hsv: hsv))
                    .onChange(of: hsv.v) { _ in onChange(hsv) }
            }
            .padding(.horizontal, 4)

            if showTemperature {
                temperatureStrip
            }
        }
    }

    private var wheelGradient: some View {
        AngularGradient(gradient: Gradient(colors: stride(from: 0.0, to: 1.0, by: 0.02).map { Color(hue: $0, saturation: 1, brightness: 1) }), center: .center)
            .overlay(
                Circle()
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            )
            .shadow(color: Color.from(hsv: hsv).opacity(0.25), radius: 12)
            .paletteGlow(Color.from(hsv: hsv), strength: 0.7)
    }

    private var saturationOverlay: some View {
        Circle()
            .fill(
                RadialGradient(colors: [Color.white.opacity(0.2), .clear], center: .center, startRadius: 10, endRadius: 120)
            )
    }

    private var puck: some View {
        let point = pointFor(hue: hsv.h/360, saturation: hsv.s)
        return Circle()
            .fill(Color.from(hsv: hsv))
            .overlay(Circle().stroke(Color.white.opacity(0.9), lineWidth: 3))
            .frame(width: 34, height: 34)
            .shadow(color: Color.from(hsv: hsv).opacity(0.45), radius: 12)
            .offset(x: point.x, y: point.y)
            .animation(Theme.animation, value: hsv)
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                let location = CGPoint(x: value.location.x - 120, y: value.location.y - 120)
                let angle = atan2(location.y, location.x)
                var hue = angle / (.pi * 2)
                if hue < 0 { hue += 1 }
                hue = magnetize(hue)
                let dist = min(1, max(0, sqrt(location.x * location.x + location.y * location.y) / 120))
                hsv.h = hue * 360
                hsv.s = dist
                onChange(hsv)
            }
    }

    private func magnetize(_ hue: Double) -> Double {
        let degrees = hue * 360
        let closest = magnetAngles.min(by: { abs($0 - degrees) < abs($1 - degrees) }) ?? degrees
        let distance = abs(closest - degrees)
        if distance < 8 { return closest / 360 }
        return hue
    }

    private func pointFor(hue: Double, saturation: Double) -> CGPoint {
        let angle = hue * 2 * .pi
        let radius = saturation * 120
        return CGPoint(x: cos(angle) * radius, y: sin(angle) * radius)
    }

    private var temperatureStrip: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Color Temperature")
                .font(.caption)
                .opacity(0.7)
            LinearGradient(colors: [Color(red: 1, green: 0.8, blue: 0.7), Color(red: 0.7, green: 0.85, blue: 1)], startPoint: .leading, endPoint: .trailing)
                .frame(height: 12)
                .cornerRadius(6)
                .overlay(
                    Circle()
                        .fill(Color.white)
                        .frame(width: 24, height: 24)
                        .offset(x: CGFloat(tempValue - 0.5) * 200)
                        .shadow(color: Color.white.opacity(0.5), radius: 6)
                        .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                            tempValue = min(1, max(0, Double(value.location.x / 200)))
                            // Map temperature strip to hue line through orange/blue
                            let warmHue: Double = 35 / 360
                            let coolHue: Double = 200 / 360
                            hsv.h = (warmHue + (coolHue - warmHue) * tempValue) * 360
                            hsv.s = 0.15 + 0.25 * (1 - abs(tempValue - 0.5) * 2)
                            onChange(hsv)
                        })
                )
        }
        .padding(12)
        .background(.ultraThinMaterial.opacity(0.1))
        .cornerRadius(16)
    }
}
