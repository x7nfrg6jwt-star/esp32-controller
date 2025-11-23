import UIKit

enum Haptics {
    static func tickSoft() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred(intensity: 0.4)
    }

    static func tickMedium() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred(intensity: 0.7)
    }

    static func tickHeavy() {
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred(intensity: 1.0)
    }

    static func thumpSoft() {
        UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.6)
    }

    static func medium() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred(intensity: 0.9)
    }
}
