import SwiftUI

struct EffectDefinition: Identifiable, Codable, Equatable {
    var id: String
    var name: String
    var category: EffectCategory
    var paramsSchema: [EffectParam]
    var defaultPalette: [String]
    var previewPixels: [Color]
}

enum EffectCategory: String, Codable, CaseIterable {
    case ambient = "Ambient"
    case motion = "Motion"
    case reactive = "Reactive"
    case utility = "Utility"
}
