import SwiftUI
import CoreMotion

final class ParallaxManager: ObservableObject {
    static let shared = ParallaxManager()
    private let motion = CMMotionManager()
    @Published var offset: CGSize = .zero
    private var lastOffset: CGSize = .zero

    private init() {
        motion.deviceMotionUpdateInterval = 1/60
        motion.startDeviceMotionUpdates(to: .main) { [weak self] data, _ in
            guard let self, let attitude = data?.attitude else { return }
            let x = CGFloat(attitude.roll) * 8
            let y = CGFloat(attitude.pitch) * 8
            let raw = CGSize(width: x, height: y)
            // Low-pass filter to avoid jitter and keep the liquid-glass feel
            let smoothing: CGFloat = 0.15
            lastOffset = CGSize(
                width: lastOffset.width * (1 - smoothing) + raw.width * smoothing,
                height: lastOffset.height * (1 - smoothing) + raw.height * smoothing
            )
            offset = lastOffset
        }
    }
}
