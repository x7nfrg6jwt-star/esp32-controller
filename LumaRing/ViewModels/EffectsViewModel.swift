import SwiftUI
import Combine

final class EffectsViewModel: ObservableObject {
    @Published var effects: [EffectDefinition] = MockStream.mockEffects()
    @Published var selectedEffect: EffectDefinition?

    func currentEffectDefinition() -> EffectDefinition? {
        selectedEffect ?? effects.first
    }

    func select(effect: EffectDefinition) {
        selectedEffect = effect
    }
}
