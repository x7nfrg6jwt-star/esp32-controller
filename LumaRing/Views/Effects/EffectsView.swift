import SwiftUI

struct EffectsView: View {
    @EnvironmentObject private var effectsViewModel: EffectsViewModel
    @EnvironmentObject private var lampViewModel: LampViewModel
    @State private var selectedEffect: EffectDefinition?
    @State private var showEditor = false

    var body: some View {
        ScrollView {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 2), spacing: 16) {
                ForEach(effectsViewModel.effects) { effect in
                    EffectCard(effect: effect, onTap: {
                        selectedEffect = effect
                        showEditor = true
                    }, onLongPress: {
                        lampViewModel.setEffect(effect)
                    })
                    .environmentObject(lampViewModel)
                }
            }
            .padding()
        }
        .sheet(item: $selectedEffect) { effect in
            EffectEditorView(effect: effect)
        }
        .navigationTitle("Effects")
    }
}
