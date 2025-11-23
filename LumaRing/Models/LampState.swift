import SwiftUI

struct LampState: Codable, Equatable {
    var power: Bool
    var brightness: Double
    var hsv: HSV
    var effectId: String
    var params: [String: Double]
    var palette: [String]
    var transport: TransportType
    var caps: Capabilities?

    init(power: Bool = true,
         brightness: Double = 0.6,
         hsv: HSV = HSV(h: 210, s: 0.9, v: 0.8),
         effectId: String = "aurora",
         params: [String: Double] = [:],
         palette: [String] = Palette.aurora.colors,
         transport: TransportType = .ble,
         caps: Capabilities? = nil) {
        self.power = power
        self.brightness = brightness
        self.hsv = hsv
        self.effectId = effectId
        self.params = params
        self.palette = palette
        self.transport = transport
        self.caps = caps
    }

    func paletteColors() -> [Color] {
        palette.compactMap { Color(hex: $0) }
    }
}
