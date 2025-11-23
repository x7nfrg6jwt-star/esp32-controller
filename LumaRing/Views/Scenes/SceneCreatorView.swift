import SwiftUI

struct SceneCreatorView: View {
    @EnvironmentObject private var scenesViewModel: ScenesViewModel
    @EnvironmentObject private var lampViewModel: LampViewModel
    @EnvironmentObject private var effectsViewModel: EffectsViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var name: String = ""

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Name")) {
                    TextField("Scene name", text: $name)
                }
                Section(header: Text("Effect")) {
                    Picker("Effect", selection: $lampViewModel.state.effectId) {
                        ForEach(effectsViewModel.effects) { effect in
                            Text(effect.name).tag(effect.id)
                        }
                    }
                }
                Section(header: Text("Palette")) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(Palette.all) { palette in
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(LinearGradient(colors: palette.colors.compactMap { Color(hex: $0) }, startPoint: .leading, endPoint: .trailing))
                                    .frame(width: 80, height: 40)
                                    .onTapGesture { lampViewModel.state.palette = palette.colors }
                            }
                        }
                    }
                }
            }
            .navigationTitle("New Scene")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let scene = SceneModel(name: name, effectId: lampViewModel.state.effectId, params: lampViewModel.state.params, brightness: lampViewModel.state.brightness, palette: lampViewModel.state.palette)
                        scenesViewModel.add(scene: scene)
                        dismiss()
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
