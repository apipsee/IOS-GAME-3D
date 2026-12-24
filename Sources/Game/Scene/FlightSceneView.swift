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
        private var game: FlightGame?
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
            guard game.phase == .playing else { return }
            let activeBoost = boosting && game.fuel > 0
            game.isBoosting = activeBoost
            flightScene.update(dt: dt, direction: direction, throttle: throttle, boosting: activeBoost)
            game.setSpeed((6 + throttle * 58) * (activeBoost ? 1.85 : 1))
            game.update(deltaTime: dt, boosting: activeBoost)
        }

        func stop() {
            displayLink?.invalidate()
            displayLink = nil
            scene = nil
            game = nil
            arView = nil
        }
    }
}
