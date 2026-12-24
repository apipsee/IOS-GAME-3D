import RealityKit
import UIKit

/// Primitive-only ship. Replace `makeEntity()` with an USDZ model without touching controls or gameplay.
enum ShipFactory {
    static func makeEntity() -> Entity {
        ModelCatalog.loadOrProcedural("ship") { makeProceduralEntity() }
    }

    private static func makeProceduralEntity() -> Entity {
        let root = Entity()
        root.name = "player_ship"

        let hullMaterial = SimpleMaterial(color: .init(white: 0.82, alpha: 1), roughness: 0.28, isMetallic: true)
        let darkMaterial = SimpleMaterial(color: .init(white: 0.12, alpha: 1), roughness: 0.42, isMetallic: true)
        let accentMaterial = SimpleMaterial(color: UIColor(red: 0.08, green: 0.8, blue: 1, alpha: 1), roughness: 0.2, isMetallic: false)
        let glowMaterial = SimpleMaterial(color: UIColor(red: 0.1, green: 0.9, blue: 1, alpha: 1), isMetallic: false)

        let fuselage = ModelEntity(mesh: .generateSphere(radius: 1), materials: [hullMaterial])
        fuselage.scale = [0.55, 0.42, 1.65]
        root.addChild(fuselage)

        let nose = ModelEntity(mesh: .generateSphere(radius: 1), materials: [hullMaterial])
        nose.scale = [0.4, 0.3, 0.72]
        nose.position = [0, 0, -1.45]
        root.addChild(nose)

        let canopy = ModelEntity(mesh: .generateSphere(radius: 1), materials: [darkMaterial])
        canopy.scale = [0.33, 0.22, 0.7]
        canopy.position = [0, 0.34, -0.25]
        root.addChild(canopy)

        for side in [-1.0, 1.0] {
            let wing = ModelEntity(mesh: .generateBox(size: [1.65, 0.08, 0.75], cornerRadius: 0.04), materials: [hullMaterial])
            wing.position = [Float(side) * 1.0, -0.03, 0.25]
            wing.orientation = simd_quatf(angle: .pi * 0.04, axis: [0, 0, 1])
            root.addChild(wing)

            let stripe = ModelEntity(mesh: .generateBox(size: [0.13, 0.095, 0.72], cornerRadius: 0.02), materials: [accentMaterial])
            stripe.position = [Float(side) * 1.65, -0.025, 0.24]
            root.addChild(stripe)

            let engine = ModelEntity(mesh: .generateSphere(radius: 1), materials: [darkMaterial])
            engine.scale = [0.25, 0.25, 0.58]
            engine.position = [Float(side) * 0.65, -0.08, 1.18]
            root.addChild(engine)

            let exhaust = ModelEntity(mesh: .generateSphere(radius: 1), materials: [glowMaterial])
            exhaust.scale = [0.15, 0.15, 0.42]
            exhaust.position = [Float(side) * 0.65, -0.08, 1.65]
            exhaust.name = side < 0 ? "engine_left" : "engine_right"
            root.addChild(exhaust)
        }

        return root
    }

    static func makeCamera() -> Entity {
        let camera = PerspectiveCamera()
        camera.camera.fieldOfViewInDegrees = 58
        camera.camera.near = 0.1
        camera.camera.far = 1800
        camera.position = [0, 3.1, 8.8]
        camera.look(at: [0, 0.25, -12], from: [0, 3.1, 8.8], relativeTo: nil)
        return camera
    }
}
