import SwiftUI

final class ScenesViewModel: ObservableObject {
    @Published var scenes: [SceneModel] = MockStream.mockScenes()

    func add(scene: SceneModel) {
        scenes.append(scene)
    }

    func update(scene: SceneModel) {
        guard let idx = scenes.firstIndex(where: { $0.id == scene.id }) else { return }
        scenes[idx] = scene
    }
}
