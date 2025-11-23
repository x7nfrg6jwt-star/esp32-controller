import ActivityKit
import SwiftUI

struct LumaRingAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var effect: String
        var brightness: Double
        var palette: [String]
    }
    var name: String
}

struct LumaRingLiveActivity: View {
    let context: ActivityViewContext<LumaRingAttributes>

    var body: some View {
        VStack {
            RingPreviewView(ledColors: MockStream.generateLEDs(palette: context.state.palette.compactMap { Color(hex: $0) }), size: 120, interaction: .constant(false), onTapLED: { _ in }, onPaint: { _,_ in }, onRotate: {_ in}, onPinch: {_ in})
            Text(context.state.effect)
                .font(.headline)
            Text("Brightness \(Int(context.state.brightness * 100))%")
                .font(.caption)
        }
        .padding()
        .background(MeshBackground(palette: context.state.palette.compactMap { Color(hex: $0) }, brightness: context.state.brightness))
    }
}
