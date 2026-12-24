import SwiftUI

@main
struct OrbitOdysseyApp: App {
    @StateObject private var game = FlightGame()
    @StateObject private var progress = ProgressStore()

    var body: some Scene {
        WindowGroup {
            GameRootView(game: game, progress: progress)
        }
    }
}
