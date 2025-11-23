import SwiftUI

struct SceneModel: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var effectId: String
    var params: [String: Double]
    var brightness: Double
    var palette: [String]
    var lastUsed: Date

    init(id: UUID = UUID(), name: String, effectId: String, params: [String: Double], brightness: Double, palette: [String], lastUsed: Date = .init()) {
        self.id = id
        self.name = name
        self.effectId = effectId
        self.params = params
        self.brightness = brightness
        self.palette = palette
        self.lastUsed = lastUsed
    }
}
