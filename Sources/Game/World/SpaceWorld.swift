import RealityKit

/// Owns every background system and advances them from the render loop.
final class SpaceWorld {
    let root = Entity()
    let planets = PlanetSystem()
    let asteroids = AsteroidBelt()
    let starfield = Starfield()

    init() {
        root.name = "space_world"
        let ambient = DirectionalLight()
        ambient.light.intensity = 1_800
        ambient.position = [0, 100, 80]
        ambient.look(at: .zero, from: ambient.position, relativeTo: nil)
        root.addChild(ambient)
        root.addChild(starfield.root)
        root.addChild(planets.root)
        root.addChild(asteroids.root)
    }

    func update(deltaTime dt: Float) {
        planets.update(deltaTime: dt)
        asteroids.update(deltaTime: dt)
    }
}
