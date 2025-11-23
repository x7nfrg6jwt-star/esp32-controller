import SwiftUI

struct EffectEditorView: View {
    var effect: EffectDefinition
    @EnvironmentObject private var lampViewModel: LampViewModel
    @State private var params: [String: Double] = [:]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 20) {
            RingPreviewView(ledColors: lampViewModel.ledColors, size: 260, interaction: .constant(false), onTapLED: { _ in }, onPaint: { _,_ in }, onRotate: {_ in}, onPinch: {_ in})
                .padding(.top)
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(effect.paramsSchema) { param in
                        let binding = Binding<Double>(
                            get: { params[param.key] ?? param.defaultValue },
                            set: { new in
                                params[param.key] = new
                                lampViewModel.state.params[param.key] = new
                            }
                        )
                        ParamSlider(title: param.displayName, value: binding, range: param.min...param.max, tint: lampViewModel.accentColor) { new in
                            lampViewModel.state.params[param.key] = new
                        }
                    }
                }
                .padding()
            }
            HStack {
                Button("Live") {
                    lampViewModel.setEffect(effect, params: params.isEmpty ? lampViewModel.state.params : params)
                }
                Spacer()
                Button("Save Scene") {
                    let scene = SceneModel(name: "Custom \(Int.random(in: 1...999))", effectId: effect.id, params: params, brightness: lampViewModel.state.brightness, palette: lampViewModel.state.palette)
                    lampViewModel.setEffect(effect, params: params)
                    lampViewModel.effectSpeed = params["speed"] ?? lampViewModel.effectSpeed
                }
                Spacer()
                Button("Close") { dismiss() }
            }
            .padding()
        }
        .onAppear { params = lampViewModel.state.params }
    }
}
