import SwiftUI

struct GameRootView: View {
    @ObservedObject var game: FlightGame
    @ObservedObject var progress: ProgressStore
    @State private var direction = CGPoint.zero
    @State private var boosting = false
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            FlightSceneView(game: game, direction: $direction, boosting: $boosting)
                .ignoresSafeArea()

            switch game.phase {
            case .menu:
                MainMenu(game: game, progress: progress)
            case .playing:
                FlightHUD(game: game, direction: $direction, boosting: $boosting)
            case .paused:
                FlightHUD(game: game, direction: $direction, boosting: $boosting)
                PauseMenu(game: game)
            case .gameOver:
                GameOverMenu(game: game, progress: progress)
            }
        }
        .preferredColorScheme(.dark)
        .statusBarHidden()
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { game.pause() }
        }
        .onChange(of: game.phase) { previous, phase in
            if phase != .playing {
                direction = .zero
                boosting = false
            }
            if phase == .gameOver || (phase == .menu && previous == .paused) {
                progress.recordRun(score: game.score, crystals: game.crystals,
                                   flightTime: game.flightTime, discoveries: game.discoveredPlanets)
            }
        }
    }
}
