import SwiftUI

struct ScenesView: View {
    @EnvironmentObject private var scenesViewModel: ScenesViewModel
    @EnvironmentObject private var lampViewModel: LampViewModel
    @State private var showCreator = false

    var body: some View {
        ScrollView {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 3), spacing: 16) {
                ForEach(scenesViewModel.scenes) { scene in
                    SceneTile(scene: scene) {
                        lampViewModel.applyScene(scene)
                    }
                    .environmentObject(lampViewModel)
                }
            }
            .padding()
        }
        .toolbar {
            Button(action: { showCreator = true }) { Image(systemName: "plus") }
        }
        .sheet(isPresented: $showCreator) {
            SceneCreatorView()
        }
        .navigationTitle("Scenes")
    }
}
