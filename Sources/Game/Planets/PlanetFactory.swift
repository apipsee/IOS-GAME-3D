import RealityKit
import simd
import UIKit

enum PlanetFactory {
    static func makePlanet(_ definition: PlanetDefinition) -> Entity {
        let root = ModelCatalog.loadOrProcedural(definition.id.rawValue) {
            makeProceduralPlanet(definition)
        }
        root.name = "planet_\(definition.id.rawValue)"
        return root
    }

    private static func makeProceduralPlanet(_ definition: PlanetDefinition) -> Entity {
        let root = Entity()
        let base = UIColor(red: CGFloat(definition.color.x), green: CGFloat(definition.color.y), blue: CGFloat(definition.color.z), alpha: 1)
        let material = SimpleMaterial(color: base, roughness: 0.82, isMetallic: false)
        let body = ModelEntity(mesh: .generateSphere(radius: definition.radius), materials: [material])
        root.addChild(body)

        // A translucent outer shell produces an atmospheric limb without external textures.
        let atmosphere = UnlitMaterial(color: UIColor(
            red: CGFloat(definition.atmosphere.x), green: CGFloat(definition.atmosphere.y),
            blue: CGFloat(definition.atmosphere.z), alpha: 0.075))
        let shell = ModelEntity(mesh: .generateSphere(radius: definition.radius * 1.065), materials: [atmosphere])
        shell.name = "atmosphere"
        root.addChild(shell)

        if definition.id == .verdant {
            let ocean = SimpleMaterial(color: UIColor(red: 0.04, green: 0.25, blue: 0.55, alpha: 1), roughness: 0.3, isMetallic: false)
            let polarBody = ModelEntity(mesh: .generateSphere(radius: definition.radius * 1.004), materials: [ocean])
            polarBody.scale = [1, 0.48, 1]
            root.addChild(polarBody)
        }
        if definition.id == .ember {
            let lava = UnlitMaterial(color: UIColor(red: 1, green: 0.18, blue: 0.01, alpha: 1))
            let band = ModelEntity(mesh: .generateSphere(radius: definition.radius * 1.008), materials: [lava])
            band.scale = [1, 0.08, 1]
            band.orientation = simd_quatf(angle: 0.35, axis: [0, 0, 1])
            root.addChild(band)
        }
        if definition.hasRings {
            let ringMaterial = SimpleMaterial(color: UIColor(red: 0.64, green: 0.78, blue: 0.9, alpha: 0.36), roughness: 0.9, isMetallic: false)
            for index in 0..<3 {
                let ringRadius = definition.radius * (1.45 + Float(index) * 0.2)
                let ring = ModelEntity(mesh: .generateSphere(radius: 1), materials: [ringMaterial])
                ring.scale = [ringRadius, 0.12, ringRadius]
                ring.orientation = simd_quatf(angle: .pi / 2, axis: [1, 0, 0])
                root.addChild(ring)
            }
        }
        return root
    }
}
