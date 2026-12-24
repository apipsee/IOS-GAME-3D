import RealityKit
import simd

/// Collectible fuel cells. Positions and visuals are deterministic so a new run
/// can be reset without rebuilding entities.
final class CrystalField {
    let root = Entity()
    private(set) var crystals: [ModelEntity] = []
    private var basePositions: [SIMD3<Float>] = []
    private var seed: UInt64 = 0xc2157a1

    init() {
        root.name = "energy_crystals"
        let mesh = MeshResource.generateBox(size: [0.9, 1.8, 0.9], cornerRadius: 0)
        let glow = UnlitMaterial(color: .init(red: 0.08, green: 0.92, blue: 1, alpha: 1))
        let core = UnlitMaterial(color: .init(red: 0.68, green: 1, blue: 1, alpha: 1))
        for index in 0..<36 {
            let crystal = ModelEntity(mesh: mesh, materials: [glow])
            crystal.name = "energy_crystal_\(index)"
            let cross = ModelEntity(mesh: mesh, materials: [core])
            cross.scale = [0.35, 0.7, 0.35]
            crystal.addChild(cross)
            crystal.orientation = simd_quatf(angle: .pi / 4, axis: [0, 1, 0])
            root.addChild(crystal)
            crystals.append(crystal)
        }
        reset()
    }

    func reset() {
        seed = 0xc2157a1
        basePositions.removeAll()
        for (index, crystal) in crystals.enumerated() {
            if crystal.parent == nil { root.addChild(crystal) }
            let position: SIMD3<Float>
            if index < 5 {
                // A short trail near spawn teaches collection before the belt.
                position = [Float(index % 2 == 0 ? -1 : 1) * 7, Float(index) * 0.8, 8 - Float(index) * 19]
            } else {
                let angle = random() * .pi * 2
                let radius: Float = 75 + random() * 440
                position = [cos(angle) * radius, (random() - 0.5) * 70, sin(angle) * radius]
            }
            basePositions.append(position)
            crystal.position = position
            crystal.scale = [1, 1, 1]
        }
    }

    func update(deltaTime dt: Float, elapsed: Float) {
        for (index, crystal) in crystals.enumerated() where crystal.parent != nil {
            crystal.orientation = crystal.orientation * simd_quatf(angle: dt * 0.9, axis: [0, 1, 0])
            crystal.position = basePositions[index] + [0, sin(elapsed * 1.7 + Float(index)) * 0.7, 0]
        }
    }

    func remove(_ crystal: ModelEntity) {
        crystal.removeFromParent()
    }

    private func random() -> Float {
        seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        return Float(seed >> 40) / Float(1 << 24)
    }
}
