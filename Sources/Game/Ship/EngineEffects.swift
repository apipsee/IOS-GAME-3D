import RealityKit
import simd

/// Small pooled engine particles. No copyrighted textures or particle assets.
final class EngineEffects {
    let root = Entity()
    private struct Particle {
        var entity: ModelEntity
        var velocity: SIMD3<Float>
        var life: Float = 0
        var maxLife: Float = 1
    }
    private var particles: [Particle] = []
    private var emitAccumulator: Float = 0
    private var seed: UInt64 = 0xe661e

    init() {
        root.name = "engine_effects"
        let mesh = MeshResource.generateSphere(radius: 0.13)
        let material = UnlitMaterial(color: .init(red: 0.08, green: 0.72, blue: 1, alpha: 0.9))
        for _ in 0..<28 {
            let entity = ModelEntity(mesh: mesh, materials: [material])
            entity.scale = [0, 0, 0]
            root.addChild(entity)
            particles.append(Particle(entity: entity, velocity: .zero))
        }
    }

    func update(deltaTime dt: Float, boosting: Bool, throttle: Float) {
        emitAccumulator += dt
        let interval: Float = boosting ? 0.012 : 0.045
        while emitAccumulator >= interval {
            emitAccumulator -= interval
            emit(boosting: boosting, throttle: throttle)
        }
        for index in particles.indices {
            guard particles[index].life > 0 else { continue }
            particles[index].life -= dt
            particles[index].entity.position += particles[index].velocity * dt
            let ratio = max(0, particles[index].life / particles[index].maxLife)
            let size = ratio * (boosting ? 1.9 : 1)
            particles[index].entity.scale = [size, size, size * 2.4]
        }
    }

    private func emit(boosting: Bool, throttle: Float) {
        guard let slot = particles.indices.first(where: { particles[$0].life <= 0 }) else { return }
        let side: Float = random() > 0.5 ? 0.43 : -0.43
        particles[slot].entity.position = [side, -0.04, 1.45]
        particles[slot].velocity = [side * 0.45 + (random() - 0.5) * 0.5, (random() - 0.5) * 0.45, 4 + throttle * 3 + (boosting ? 9 : 0)]
        particles[slot].maxLife = boosting ? 0.62 : 0.4
        particles[slot].life = particles[slot].maxLife
    }

    private func random() -> Float {
        seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        return Float(seed >> 40) / Float(1 << 24)
    }
}
