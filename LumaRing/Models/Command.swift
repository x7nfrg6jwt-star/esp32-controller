import Foundation

enum Command: Encodable {
    case hello
    case getCaps
    case setPower(Bool)
    case setBrightness(Double)
    case setColor(HSV)
    case setPixel(index: Int, rgb: (Int, Int, Int))
    case setEffect(id: String, params: [String: Double], palette: [String])
    case saveScene(name: String)

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .hello:
            try container.encode("hello", forKey: .cmd)
            try container.encode("lumarang-ios", forKey: .client)
            try container.encode(1, forKey: .v)
        case .getCaps:
            try container.encode("getCaps", forKey: .cmd)
        case .setPower(let on):
            try container.encode("setPower", forKey: .cmd)
            try container.encode(on, forKey: .on)
        case .setBrightness(let v):
            try container.encode("setBrightness", forKey: .cmd)
            try container.encode(v, forKey: .v)
        case .setColor(let hsv):
            try container.encode("setColor", forKey: .cmd)
            try container.encode(hsv.h, forKey: .h)
            try container.encode(hsv.s, forKey: .s)
            try container.encode(hsv.v, forKey: .v)
        case .setPixel(let index, let rgb):
            try container.encode("setPixel", forKey: .cmd)
            try container.encode(index, forKey: .i)
            try container.encode(rgb.0, forKey: .r)
            try container.encode(rgb.1, forKey: .g)
            try container.encode(rgb.2, forKey: .b)
        case .setEffect(let id, let params, let palette):
            try container.encode("setEffect", forKey: .cmd)
            try container.encode(id, forKey: .id)
            try container.encode(params, forKey: .params)
            try container.encode(palette, forKey: .palette)
        case .saveScene(let name):
            try container.encode("saveScene", forKey: .cmd)
            try container.encode(name, forKey: .name)
        }
    }

    enum CodingKeys: String, CodingKey {
        case cmd, client, v, on, h, s, b, r, g, i, id, params, palette, name
    }
}

struct DeviceResponse: Decodable {
    var ok: Bool?
    var caps: Capabilities?
    var state: LampState?
}
