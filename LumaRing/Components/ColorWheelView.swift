import SwiftUI

struct ColorWheelView: View {
    @Binding var hsv: HSV
    var onChange: (HSV) -> Void

    var body: some View {
        ZStack {
            AngularGradient(gradient: Gradient(colors: stride(from: 0.0, to: 1.0, by: 0.05).map { Color(hue: $0, saturation: 1, brightness: 1) }), center: .center)
                .mask(Circle().strokeBorder(lineWidth: 40))
            Circle()
                .fill(Color.from(hsv: hsv))
                .frame(width: 80, height: 80)
                .shadow(color: Color.from(hsv: hsv).opacity(0.5), radius: 12)
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            let vector = CGVector(dx: value.location.x - 120, dy: value.location.y - 120)
                            let angle = atan2(vector.dy, vector.dx)
                            var hue = angle / (.pi * 2)
                            if hue < 0 { hue += 1 }
                            hsv.h = hue * 360
                            onChange(hsv)
                        }
                )
        }
        .frame(width: 240, height: 240)
    }
}
