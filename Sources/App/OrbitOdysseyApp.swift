import SwiftUI

@main
struct OrbitOdysseyApp: App {
    @StateObject private var game = FlightGame()
    @StateObject private var progress = ProgressStore()
    private let isRunningTests = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil

    var body: some Scene {
        WindowGroup {
            if isRunningTests {
                Color.black
            } else {
                GameRootView(game: game, progress: progress)
            }
        }
    }
}
