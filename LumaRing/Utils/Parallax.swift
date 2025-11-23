import SwiftUI
import CoreMotion

final class ParallaxManager: ObservableObject {
    static let shared = ParallaxManager()
    private let motion = CMMotionManager()
    @Published var offset: CGSize = .zero

    private init() {
        motion.deviceMotionUpdateInterval = 1/60
        motion.startDeviceMotionUpdates(to: .main) { data, _ in
            guard let attitude = data?.attitude else { return }
            let x = CGFloat(attitude.roll) * 8
            let y = CGFloat(attitude.pitch) * 8
            self.offset = CGSize(width: x, height: y)
        }
    }
}
