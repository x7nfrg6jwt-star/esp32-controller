import SwiftUI

struct MeshBackground: View {
    var palette: [Color]
    var brightness: Double
    @State private var animate = false

    var body: some View {
        ZStack {
            RadialGradient(colors: [.black, Color.black.opacity(0.9), Color.black.opacity(0.85)], center: .center, startRadius: 80, endRadius: 520)
                .ignoresSafeArea()
            animatedGradient
                .blendMode(.screen)
                .opacity(0.08 + 0.12 * brightness)
                .blur(radius: 60)
            vignette
            noiseLayer
        }
        .drawingGroup()
    }

    private var animatedGradient: some View {
        TimelineView(.animation) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            let colors = palette.isEmpty ? [Color.cyan, Color.blue] : palette
            let shift = sin(time / 6)
            let shift2 = cos(time / 7)
            return AngularGradient(
                gradient: Gradient(colors: colors),
                center: UnitPoint(x: 0.5 + 0.05 * shift, y: 0.5 + 0.05 * shift2)
            )
        }
    }

    private var vignette: some View {
        RadialGradient(gradient: Gradient(colors: [Color.black.opacity(0), Color.black.opacity(0.35)]), center: .center, startRadius: 120, endRadius: 520)
            .allowsHitTesting(false)
    }

    private var noiseLayer: some View {
        Image(uiImage: NoiseTexture.shared.image)
            .resizable()
            .scaledToFill()
            .opacity(0.02)
            .blendMode(.softLight)
            .ignoresSafeArea()
            .allowsHitTesting(false)
    }
}

final class NoiseTexture {
    static let shared = NoiseTexture()
    let image: UIImage

    private init() {
        let size = CGSize(width: 512, height: 512)
        UIGraphicsBeginImageContext(size)
        guard let ctx = UIGraphicsGetCurrentContext() else {
            image = UIImage()
            return
        }
        for _ in 0..<8000 {
            let x = CGFloat.random(in: 0..<size.width)
            let y = CGFloat.random(in: 0..<size.height)
            let alpha = CGFloat.random(in: 0.02...0.08)
            ctx.setFillColor(UIColor(white: 1, alpha: alpha).cgColor)
            ctx.fill(CGRect(x: x, y: y, width: 1, height: 1))
        }
        image = UIGraphicsGetImageFromCurrentImageContext() ?? UIImage()
        UIGraphicsEndImageContext()
    }
}
