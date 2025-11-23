import Foundation

struct EffectParam: Identifiable, Codable, Equatable {
    enum ControlType: String, Codable {
        case slider
        case toggle
        case option
    }

    var id: String { key }
    let key: String
    let displayName: String
    let min: Double
    let max: Double
    let step: Double
    let defaultValue: Double
    let control: ControlType
}
