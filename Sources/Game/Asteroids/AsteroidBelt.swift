import RealityKit
import simd

final class AsteroidBelt {
    let root = Entity()
    private(set) var asteroids: [ModelEntity] = []
    private var seed: UInt64 = 0xa57e201d

    init() {
        root.name = "asteroid_belt"
        let mesh = MeshResource.generateSphere(radius: 1)
        let materials = [
            SimpleMaterial(color: .init(red: 0.24, green: 0.21, blue: 0.19, alpha: 1), roughness: 0.95, isMetallic: false),
            SimpleMaterial(color: .init(red: 0.35, green: 0.31, blue: 0.27, alpha: 1), roughness: 1, isMetallic: false),
            SimpleMaterial(color: .init(red: 0.17, green: 0.17, blue: 0.2, alpha: 1), roughness: 0.88, isMetallic: true)
        ]
        for index in 0..<110 {
            let asteroid = ModelEntity(mesh: mesh, materials: [materials[index % materials.count]])
            let angle = Float(index) / 110 * .pi * 2 + random() * 0.08
            let radius: Float = 300 + random() * 48
            asteroid.position = [cos(angle) * radius, (random() - 0.5) * 30, sin(angle) * radius]
            let size = 0.45 + random() * 1.55
            asteroid.scale = [size * (0.8 + random() * 0.5), size * (0.7 + random() * 0.5), size]
            asteroid.orientation = simd_quatf(randomUnit() * .pi * 2, axis: [random() - 0.5, random() - 0.5, random() - 0.5])
            root.addChild(asteroid)
            asteroids.append(asteroid)
        }
    }

    func update(deltaTime dt: Float) {
        root.orientation = root.orientation * simd_quatf(angle: dt * 0.003, axis: [0, 1, 0])
    }

    private mutating func random() -> Float {
        seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        return Float(seed >> 40) / Float(1 << 24)
    }

    private mutating func randomUnit() -> Float { random() * 2 - 1 }
}
