import Foundation

struct Capabilities: Codable, Equatable {
    var leds: Int
    var fpsMax: Int
    var effects: [String]
    var params: [String: [String]]
}
