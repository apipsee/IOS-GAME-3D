import RealityKit
import UIKit
import simd

/// A low-draw-call procedural sky: shared sphere geometry, unlit materials,
/// hundreds of stars, and translucent nebula volumes at a distance.
final class Starfield {
    let root = Entity()

    init() {
        root.name = "starfield"
        let mesh = MeshResource.generateSphere(radius: 1)
        let white = UnlitMaterial(color: .init(white: 0.9, alpha: 1))
        let blue = UnlitMaterial(color: .init(red: 0.48, green: 0.74, blue: 1, alpha: 1))
        let violet = UnlitMaterial(color: .init(red: 0.76, green: 0.56, blue: 1, alpha: 1))

        var seed: UInt64 = 0x4f52424954
        func random() -> Float {
            seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Float(seed >> 40) / Float(1 << 24)
        }

        for index in 0..<420 {
            let theta = random() * .pi * 2
            let z = random() * 2 - 1
            let radial = sqrt(max(0, 1 - z * z))
            let distance = 780 + random() * 430
            let star = ModelEntity(mesh: mesh, materials: [index % 7 == 0 ? blue : (index % 11 == 0 ? violet : white)])
            star.position = [cos(theta) * radial * distance, z * distance, sin(theta) * radial * distance]
            let size = 0.7 + random() * 1.9
            star.scale = [size, size, size]
            root.addChild(star)
        }

        let nebulaColors: [UIColor] = [
            UIColor(red: 0.3, green: 0.08, blue: 0.7, alpha: 0.022),
            UIColor(red: 0.02, green: 0.35, blue: 0.8, alpha: 0.024),
            UIColor(red: 0.75, green: 0.08, blue: 0.38, alpha: 0.018)
        ]
        for index in 0..<15 {
            let material = UnlitMaterial(color: nebulaColors[index % nebulaColors.count])
            let cloud = ModelEntity(mesh: mesh, materials: [material])
            let angle = Float(index) * 2.39996
            cloud.position = [cos(angle) * 900, sin(angle * 1.7) * 380, sin(angle) * 900]
            let size: Float = 140 + Float(index % 4) * 35
            cloud.scale = [size * 1.8, size * 0.65, size]
            root.addChild(cloud)
        }
    }
}
