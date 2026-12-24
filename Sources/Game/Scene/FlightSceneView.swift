import SwiftUI
import RealityKit

struct FlightSceneView: UIViewRepresentable {
    let game: FlightGame
    @Binding var direction: CGPoint
    @Binding var boosting: Bool

    func makeUIView(context: Context) -> ARView {
        let view = ARView(frame: .zero, cameraMode: .nonAR, automaticallyConfigureSession: false)
        view.backgroundColor = .black
        context.coordinator.attach(to: view, game: game)
        return view
    }

    func updateUIView(_ uiView: ARView, context: Context) {
        context.coordinator.direction = direction
        context.coordinator.boosting = boosting
        context.coordinator.throttle = game.throttle
    }

    static func dismantleUIView(_ uiView: ARView, coordinator: Coordinator) {
        coordinator.stop()
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    @MainActor
    final class Coordinator: NSObject {
        private weak var arView: ARView?
        private var displayLink: CADisplayLink?
        private var scene: FlightScene?
        private var simulation: GameSimulation?
        private var lastPhase: FlightGame.Phase?
        private var game: FlightGame?
        private let audio = ProceduralAudio()
        private var lastCrystals = 0
        private var lastShield: Float = 100
        private var lastDiscoveries = 0
        private var lastTime: CFTimeInterval = 0
        var direction = CGPoint.zero
        var boosting = false
        var throttle: Float = 0.35

        func attach(to view: ARView, game: FlightGame) {
            arView = view
            self.game = game
            let flightScene = FlightScene()
            flightScene.reset()
            scene = flightScene
            simulation = GameSimulation(scene: flightScene, game: game)
            lastPhase = game.phase
            lastCrystals = game.crystals
            lastShield = game.shield
            lastDiscoveries = game.discoveredPlanets.count
            audio.start()
            let anchor = AnchorEntity()
            anchor.addChild(flightScene.root)
            view.scene.anchors.append(anchor)
            displayLink = CADisplayLink(target: self, selector: #selector(tick))
            displayLink?.preferredFrameRateRange = CAFrameRateRange(minimum: 60, maximum: 120, preferred: 120)
            displayLink?.add(to: .main, forMode: .common)
        }

        @objc private func tick(_ link: CADisplayLink) {
            guard let flightScene = scene, let game, link.timestamp > 0 else { return }
            let dt = lastTime == 0 ? 1.0 / 60.0 : min(0.05, Float(link.timestamp - lastTime))
            lastTime = link.timestamp
            if let simulation, lastPhase != game.phase {
                if game.phase == .playing, lastPhase == .menu || lastPhase == .gameOver {
                    flightScene.reset()
                    simulation.reset()
                    lastCrystals = game.crystals
                    lastShield = game.shield
                    lastDiscoveries = game.discoveredPlanets.count
                }
                lastPhase = game.phase
            }
            audio.update(throttle: throttle, boosting: boosting && game.phase == .playing, playing: game.phase == .playing)
            guard game.phase == .playing else { return }
            let activeBoost = boosting && game.fuel > 0
            flightScene.update(dt: dt, direction: direction, throttle: throttle, boosting: activeBoost)
            game.setSpeed(flightScene.currentSpeed)
            simulation?.update(deltaTime: dt, boosting: activeBoost, speed: flightScene.currentSpeed)
            if game.crystals > lastCrystals { audio.playPickup(); lastCrystals = game.crystals }
            if game.shield < lastShield { audio.playHit(); lastShield = game.shield }
            if game.discoveredPlanets.count > lastDiscoveries { audio.playScan(); lastDiscoveries = game.discoveredPlanets.count }
        }

        func stop() {
            displayLink?.invalidate()
            displayLink = nil
            scene = nil
            simulation = nil
            game = nil
            arView = nil
        }
    }
}
