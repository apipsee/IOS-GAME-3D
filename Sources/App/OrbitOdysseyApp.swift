import SwiftUI
import RealityKit

@main
struct OrbitOdysseyApp: App {
    @StateObject private var game = FlightGame()

    var body: some Scene {
        WindowGroup {
            GameRootView(game: game)
        }
    }
}
