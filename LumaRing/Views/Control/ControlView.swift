import SwiftUI

struct ControlView: View {
    @EnvironmentObject private var lampViewModel: LampViewModel
    @EnvironmentObject private var effectsViewModel: EffectsViewModel
    @EnvironmentObject private var scenesViewModel: ScenesViewModel
    @EnvironmentObject private var deviceViewModel: DeviceViewModel
    @State private var interaction = false
    @State private var showPixelSheet = false

    var body: some View {
        VStack(spacing: 20) {
            HStack {
                VStack(alignment: .leading) {
                    Text("LumaRing")
                        .font(.largeTitle.bold())
                    Text("Liquid light control")
                        .font(.caption)
                        .opacity(0.6)
                }
                Spacer()
                Button(action: { deviceViewModel.toggleSheet() }) {
                    HStack(spacing: 8) {
                        Text(deviceViewModel.deviceName)
                        Text(lampViewModel.state.transport.rawValue)
                            .font(.caption)
                            .padding(6)
                            .background(Color.white.opacity(0.08))
                            .cornerRadius(10)
                    }
                }
                .glassPillStyle(tint: lampViewModel.accentColor, glowStrength: lampViewModel.state.brightness)
            }
            .padding(.horizontal)

            RingPreviewView(ledColors: lampViewModel.ledColors, interaction: $interaction, onTapLED: { _ in
                showPixelSheet = true
            }, onPaint: { idx, color in
                lampViewModel.editPixel(index: idx, color: color)
            }, onRotate: { angle in
                lampViewModel.effectSpeed = max(0, min(1, angle/360))
            }, onPinch: { scale in
                if scale > 1.1 { showPixelSheet = true }
            })
            .onLongPressGesture { showPixelSheet = true }
            .sheet(isPresented: $showPixelSheet) {
                PixelModeSheet(colors: lampViewModel.ledColors) { idx in
                    lampViewModel.editPixel(index: idx, color: lampViewModel.ledColors[idx])
                }
            }

            VStack(spacing: 16) {
                ColorCard(hsv: $lampViewModel.state.hsv, palettes: Palette.all, onChange: { hsv in
                    lampViewModel.updateColor(hsv)
                }, onPalette: { palette in
                    lampViewModel.state.palette = palette.colors
                })
                BrightnessCard(brightness: $lampViewModel.state.brightness) { value in
                    lampViewModel.updateBrightness(value)
                }
                EffectInspectorCard(effect: effectsViewModel.currentEffectDefinition(), params: $lampViewModel.state.params, tint: lampViewModel.accentColor) { key, value in
                    lampViewModel.state.params[key] = value
                    if let effect = effectsViewModel.currentEffectDefinition() {
                        lampViewModel.setEffect(effect, params: lampViewModel.state.params)
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}
