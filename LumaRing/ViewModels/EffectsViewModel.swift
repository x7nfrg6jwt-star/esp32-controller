import SwiftUI
import Combine

final class EffectsViewModel: ObservableObject {
    @Published var effects: [EffectDefinition] = MockStream.mockEffects()
    @Published var highlightedEffectId: String?

    func currentEffectDefinition(for id: String?) -> EffectDefinition? {
        guard let id else { return effects.first }
        return effects.first(where: { $0.id == id })
    }

    func syncSelection(effectId: String) {
        highlightedEffectId = effectId
    }
}
