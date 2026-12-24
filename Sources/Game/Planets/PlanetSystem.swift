import RealityKit
import simd

final class PlanetSystem {
    let root = Entity()
    private var planets: [(definition: PlanetDefinition, entity: Entity)] = []
    private var elapsed: Float = 0

    init() {
        root.name = "planet_system"
        let sunMaterial = UnlitMaterial(color: .init(red: 1, green: 0.56, blue: 0.12, alpha: 1))
        let sun = ModelEntity(mesh: .generateSphere(radius: 22), materials: [sunMaterial])
        sun.name = "star_sol"
        root.addChild(sun)

        let coronaMaterial = UnlitMaterial(color: .init(red: 1, green: 0.31, blue: 0.04, alpha: 0.09))
        let corona = ModelEntity(mesh: .generateSphere(radius: 28), materials: [coronaMaterial])
        root.addChild(corona)

        for definition in PlanetDefinition.all {
            let planet = PlanetFactory.makePlanet(definition)
            root.addChild(planet)
            planets.append((definition, planet))
        }
        update(deltaTime: 0)
    }

    func entity(for id: PlanetID) -> Entity? {
        planets.first { $0.definition.id == id }?.entity
    }

    func update(deltaTime dt: Float) {
        elapsed += dt
        for (definition, entity) in planets {
            let angle = definition.initialAngle + elapsed * (.pi * 2 / definition.orbitalPeriod)
            entity.position = [cos(angle) * definition.orbitRadius, sin(angle * 0.7) * 4, sin(angle) * definition.orbitRadius]
            let spin = simd_quatf(angle: elapsed * definition.spinSpeed, axis: [0, 1, 0])
            let tilt = simd_quatf(angle: definition.axialTilt, axis: [0, 0, 1])
            entity.orientation = tilt * spin
        }
    }
}
