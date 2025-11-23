import SwiftUI

struct Palette: Identifiable, Codable, Equatable {
    var id: String { name }
    let name: String
    let colors: [String]

    static let aurora = Palette(name: "Aurora", colors: ["#66CCFF", "#3A7BFF", "#8D4BFF", "#2EF1C8"])
    static let cosmic = Palette(name: "Cosmic", colors: ["#5C2DFF", "#FF3DAE", "#3BFEFF", "#0B1CFF"])
    static let lava = Palette(name: "Lava", colors: ["#FF4A1C", "#FFB347", "#FF0055", "#FFD166"])
    static let forest = Palette(name: "Forest", colors: ["#1DB954", "#00FFB3", "#86FCA0", "#0B3D2E"])
    static let snowDrift = Palette(name: "Snow Drift", colors: ["#EAF6FF", "#C7E6FF", "#FFFFFF", "#DDEBFF"])

    static let all: [Palette] = [.aurora, .cosmic, .lava, .forest, .snowDrift]
}
