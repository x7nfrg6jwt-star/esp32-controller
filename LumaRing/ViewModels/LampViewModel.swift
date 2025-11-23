import SwiftUI
import Combine

final class LampViewModel: ObservableObject {
    @Published var state: LampState = MockStream.mockState()
    @Published var ledColors: [Color] = MockStream.generateLEDs(palette: MockStream.mockState().paletteColors())
    @Published var accentColor: Color = Color.from(hsv: MockStream.mockState().hsv)
    @Published var showNowPlayingBar: Bool = true
    @Published var effectProgress: Double = 0
    @Published var effectSpeed: Double = 0.7

    private var cancellables: Set<AnyCancellable> = []
    private let debouncer = Debouncer(queue: .main)
    private var effectsViewModel: EffectsViewModel?
    private var scenesViewModel: ScenesViewModel?
    private var deviceViewModel: DeviceViewModel?

    init() {
        NotificationCenter.default.publisher(for: .deviceResponse)
            .compactMap { $0.object as? DeviceResponse }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] response in
                guard let self else { return }
                if let caps = response.caps { self.state.caps = caps }
                if let newState = response.state { self.merge(state: newState) }
            }
            .store(in: &cancellables)
    }

    func bind(effects: EffectsViewModel, scenes: ScenesViewModel, device: DeviceViewModel) {
        self.effectsViewModel = effects
        self.scenesViewModel = scenes
        self.deviceViewModel = device
        effects.syncSelection(effectId: state.effectId)
        requestCapabilitiesIfNeeded()
    }

    func startMockStream() {
        // Simulate motion of ring for previews at 60fps
        Timer.publish(every: 1/60, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                self.effectProgress = (self.effectProgress + 0.01).truncatingRemainder(dividingBy: 1)
                let paletteColors = self.state.paletteColors()
                self.ledColors = self.ledColors.enumerated().map { idx, _ in
                    let phase = Double(idx) / Double(self.ledColors.count)
                    let hueShift = (self.effectProgress + phase).truncatingRemainder(dividingBy: 1)
                    let base = paletteColors[Int(Double(paletteColors.count) * phase) % max(paletteColors.count, 1)]
                    return Color(hue: hueShift, saturation: 0.9, brightness: self.state.brightness).mix(with: base, amount: 0.5)
                }
            }
            .store(in: &cancellables)
    }

    func updateBrightness(_ value: Double) {
        state.brightness = value
        debounceSend(.setBrightness(value))
    }

    func updateColor(_ hsv: HSV) {
        state.hsv = hsv
        accentColor = Color.from(hsv: hsv)
        debounceSend(.setColor(hsv))
    }

    func setEffect(_ effect: EffectDefinition, params: [String: Double]? = nil, palette: [String]? = nil) {
        state.effectId = effect.id
        state.params = params ?? effect.paramsSchema.reduce(into: [:]) { $0[$1.key] = $1.defaultValue }
        state.palette = palette ?? effect.defaultPalette
        effectSpeed = state.params["speed"] ?? 0.5
        Haptics.tickMedium()
        send(.setEffect(id: effect.id, params: state.params, palette: state.palette))
        effectsViewModel?.syncSelection(effectId: effect.id)
    }

    func applyScene(_ scene: SceneModel) {
        state.effectId = scene.effectId
        state.params = scene.params
        state.palette = scene.palette
        state.brightness = scene.brightness
        Haptics.tickHeavy()
        send(.setEffect(id: scene.effectId, params: scene.params, palette: scene.palette))
        send(.setBrightness(scene.brightness))
    }

    func togglePower() {
        state.power.toggle()
        Haptics.tickSoft()
        send(.setPower(state.power))
    }

    func editPixel(index: Int, color: Color) {
        let rgb = color.toRGB255()
        send(.setPixel(index: index, rgb: rgb))
    }

    func nextEffect(from effects: EffectsViewModel) {
        guard let current = effects.effects.firstIndex(where: { $0.id == state.effectId }) else { return }
        let next = effects.effects[(current + 1) % effects.effects.count]
        setEffect(next)
    }

    private func debounceSend(_ command: Command) {
        debouncer.debounce(interval: 1/60) { [weak self] in
            self?.send(command)
        }
    }

    private func send(_ command: Command) {
        // Use transport manager if needed
        deviceViewModel?.transportManager.send(command)
    }

    private func merge(state newState: LampState) {
        state.power = newState.power
        state.brightness = newState.brightness
        state.hsv = newState.hsv
        state.effectId = newState.effectId
        state.params = newState.params
        state.palette = newState.palette
        accentColor = Color.from(hsv: newState.hsv)
        effectsViewModel?.syncSelection(effectId: newState.effectId)
    }

    private func requestCapabilitiesIfNeeded() {
        guard state.caps == nil else { return }
        send(.hello)
        send(.getCaps)
    }
}

private extension Color {
    func toRGB255() -> (Int, Int, Int) {
        let ui = UIColor(self)
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        return (Int(r * 255), Int(g * 255), Int(b * 255))
    }

    func mix(with other: Color, amount: Double) -> Color {
        let ui1 = UIColor(self)
        let ui2 = UIColor(other)
        var r1: CGFloat = 0; var g1: CGFloat = 0; var b1: CGFloat = 0; var a1: CGFloat = 0
        var r2: CGFloat = 0; var g2: CGFloat = 0; var b2: CGFloat = 0; var a2: CGFloat = 0
        ui1.getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
        ui2.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)
        let r = r1 * (1 - amount) + r2 * amount
        let g = g1 * (1 - amount) + g2 * amount
        let b = b1 * (1 - amount) + b2 * amount
        return Color(red: Double(r), green: Double(g), blue: Double(b))
    }
}
