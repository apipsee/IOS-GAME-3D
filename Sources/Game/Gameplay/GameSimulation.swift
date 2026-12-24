import RealityKit
import simd

/// Rules that require scene positions: pickup, collisions, scanning, and radar.
@MainActor
final class GameSimulation {
    private let scene: FlightScene
    private let game: FlightGame
    let crystals = CrystalField()
    private var elapsed: Float = 0
    private var scanTime: Float = 0
    private var scannedTarget: PlanetID?
    private var hitTimes: [ObjectIdentifier: Float] = [:]
    private var radarTimer: Float = 0

    init(scene: FlightScene, game: FlightGame) {
        self.scene = scene
        self.game = game
        scene.ship.addChild(crystals.root)
        reset()
    }

    func reset() {
        elapsed = 0
        scanTime = 0
        scannedTarget = nil
        hitTimes.removeAll()
        crystals.reset()
        game.updateScan(target: nil, progress: 0)
        game.updateRadarContacts([])
    }

    func update(deltaTime dt: Float, boosting: Bool, speed: Float) {
        guard game.phase == .playing else { return }
        elapsed += dt
        game.isBoosting = boosting
        crystals.update(deltaTime: dt, elapsed: elapsed)
        game.update(deltaTime: dt, boosting: boosting)
        guard game.phase == .playing else { return }
        updateCrystals()
        updateAsteroids()
        updateScan(deltaTime: dt)
        radarTimer += dt
        if radarTimer >= 0.1 {
            radarTimer = 0
            updateRadar()
        }
        // Kept here to make simulation rule ordering explicit.
        _ = speed
    }

    private func updateCrystals() {
        for crystal in crystals.crystals where crystal.parent != nil {
            if simd_length_squared(crystal.position(relativeTo: scene.ship)) < 16 {
                crystals.remove(crystal)
                game.addFuel(22)
                game.showMessage("KRISTAL ENERGI  +22 BAHAN BAKAR")
            }
        }
    }

    private func updateAsteroids() {
        let shipPosition = scene.ship.position(relativeTo: scene.root)
        for asteroid in scene.world.asteroids.asteroids {
            let key = ObjectIdentifier(asteroid)
            let position = asteroid.position(relativeTo: scene.root)
            let distance = simd_distance(position, shipPosition)
            let asteroidRadius = max(abs(asteroid.scale.x), abs(asteroid.scale.y), abs(asteroid.scale.z))
            if distance < asteroidRadius + 2.2, elapsed - (hitTimes[key] ?? -10) > 1.4 {
                hitTimes[key] = elapsed
                game.applyCollision()
                game.showMessage("TABRAKAN ASTEROID  PERISAI -20")
                let away = (shipPosition - position)
                if simd_length(away) > 0.001 {
                    scene.ship.position += simd_normalize(away) * 2.5
                }
                if game.phase != .playing { return }
            }
        }
    }

    private func updateScan(deltaTime dt: Float) {
        let shipPosition = scene.ship.position(relativeTo: scene.root)
        var nearest: (definition: PlanetDefinition, surfaceDistance: Float)?
        for definition in PlanetDefinition.all {
            guard let entity = scene.world.planets.entity(for: definition.id) else { continue }
            let position = entity.position(relativeTo: scene.root)
            let surfaceDistance = max(0, simd_distance(position, shipPosition) - definition.radius)
            if surfaceDistance < 85, let current = nearest {
                if surfaceDistance < current.surfaceDistance { nearest = (definition, surfaceDistance) }
            } else if surfaceDistance < 85 {
                nearest = (definition, surfaceDistance)
            }
        }
        guard let target = nearest else {
            scanTime = 0
            scannedTarget = nil
            game.updateScan(target: nil, progress: 0)
            return
        }
        if scannedTarget != target.definition.id { scanTime = 0 }
        scannedTarget = target.definition.id
        scanTime += dt * (target.surfaceDistance < 45 ? 1 : 0.55)
        let progress = min(1, scanTime / 1.6)
        game.updateScan(target: target.definition.id, progress: progress)
        if progress >= 1 { game.discover(target.definition.id) }
    }

    private func updateRadar() {
        let shipPosition = scene.ship.position(relativeTo: scene.root)
        let inverseOrientation = scene.ship.orientation(relativeTo: scene.root).inverse
        var contacts: [(distance: Float, contact: FlightGame.RadarContact)] = []

        func append(_ position: SIMD3<Float>, kind: FlightGame.RadarContact.Kind) {
            let delta = position - shipPosition
            let distance = simd_length(delta)
            guard distance < 520 else { return }
            let local = inverseOrientation.act(delta)
            let denominator = max(distance, 0.001)
            contacts.append((distance, .init(x: max(-1, min(1, local.x / denominator)), y: max(-1, min(1, local.z / denominator)), kind: kind)))
        }
        for definition in PlanetDefinition.all {
            if let entity = scene.world.planets.entity(for: definition.id) {
                append(entity.position(relativeTo: scene.root), kind: .planet)
            }
        }
        for crystal in crystals.crystals where crystal.parent != nil {
            append(crystal.position(relativeTo: scene.root), kind: .crystal)
        }
        for asteroid in scene.world.asteroids.asteroids {
            append(asteroid.position(relativeTo: scene.root), kind: .asteroid)
        }
        game.updateRadarContacts(contacts.sorted { $0.distance < $1.distance }.prefix(20).map(\.contact))
    }
}
