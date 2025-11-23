import SwiftUI

struct HSV: Codable, Equatable {
    var h: Double // 0-360
    var s: Double // 0-1
    var v: Double // 0-1
}

extension Color {
    init?(hex: String) {
        var cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleaned.hasPrefix("#") { cleaned.removeFirst() }
        guard let int = UInt64(cleaned, radix: 16) else { return nil }
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double(int & 0xFF) / 255.0
        self = Color(red: r, green: g, blue: b)
    }

    func toHSV() -> HSV {
        let uiColor = UIColor(self)
        var h: CGFloat = 0
        var s: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0
        uiColor.getHue(&h, saturation: &s, brightness: &b, alpha: &a)
        return HSV(h: Double(h) * 360, s: Double(s), v: Double(b))
    }

    static func from(hsv: HSV) -> Color {
        Color(hue: hsv.h / 360, saturation: hsv.s, brightness: hsv.v)
    }
}
