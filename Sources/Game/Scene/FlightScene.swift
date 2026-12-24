import RealityKit
import UIKit

@MainActor
final class FlightScene {
    let root = Entity()
    let ship: Entity
    let camera = ShipFactory.makeCamera()
    let world = SpaceWorld()
    let engineEffects = EngineEffects()
    private(set) var currentSpeed: Float = 0
    private(set) var yaw: Float = 0
    private(set) var pitch: Float = 0
    private(set) var distanceTravelled: Float = 0

    init() {
        ship = ShipFactory.makeEntity()
        root.addChild(ship)
        ship.addChild(camera)
        ship.addChild(engineEffects.root)
        root.name = "flight_world"
        root.addChild(world.root)
        reset()
    }

    func update(dt: Float, direction: CGPoint, throttle: Float, boosting: Bool) {
        world.update(deltaTime: dt)
        let deadZone: CGFloat = 0.06
        let x = abs(direction.x) < deadZone ? 0 : direction.x
        let y = abs(direction.y) < deadZone ? 0 : direction.y
        let responsiveness: Float = 1.45
        yaw -= Float(x) * responsiveness * dt
        pitch = max(-1.05, min(1.05, pitch - Float(y) * 1.15 * dt))

        let yawRotation = simd_quatf(angle: yaw, axis: [0, 1, 0])
        let pitchRotation = simd_quatf(angle: pitch, axis: [1, 0, 0])
        ship.orientation = yawRotation * pitchRotation

        let forward = ship.orientation.act([0, 0, -1])
        let baseSpeed: Float = 6 + throttle * 58
        let speed = baseSpeed * (boosting ? 1.85 : 1)
        currentSpeed = speed
        ship.position += forward * speed * dt
        distanceTravelled += speed * dt

        if let visual = ship.children.first(where: { $0.name.isEmpty }) as? ModelEntity {
            visual.orientation = simd_quatf(angle: -Float(x) * 0.28, axis: [0, 0, 1])
        }
        for name in ["engine_left", "engine_right"] {
            if let engine = ship.children.first(where: { $0.name == name }) {
                let flicker: Float = boosting ? 1.8 : 0.9 + throttle * 0.5
                engine.scale = [0.15 * flicker, 0.15 * flicker, 0.42 * flicker]
            }
        }
        engineEffects.update(deltaTime: dt, boosting: boosting, throttle: throttle)
    }

    func reset() {
        yaw = 0
        pitch = 0
        distanceTravelled = 0
        currentSpeed = 0
        ship.position = [0, 0, 30]
        ship.orientation = simd_quatf(angle: 0, axis: [0, 1, 0])
    }
}
