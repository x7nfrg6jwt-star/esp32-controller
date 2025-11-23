import SwiftUI

struct EffectInspectorCard: View {
    var effect: EffectDefinition?
    @Binding var params: [String: Double]
    var tint: Color
    var onChange: (String, Double) -> Void

    var body: some View {
        GlassCard(tint: tint, glow: 1) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Effect Controls")
                        .font(.title3.bold())
                    Spacer()
                    Text(effect?.name ?? "")
                        .font(.caption)
                        .opacity(0.7)
                }
                if let effect = effect {
                    ForEach(effect.paramsSchema) { param in
                        let binding = Binding<Double>(
                            get: { params[param.key] ?? param.defaultValue },
                            set: { new in
                                params[param.key] = new
                                onChange(param.key, new)
                            }
                        )
                        ParamSlider(title: param.displayName, value: binding, range: param.min...param.max, tint: tint.opacity(0.8)) { new in
                            onChange(param.key, new)
                        }
                    }
                }
            }
        }
    }
}
