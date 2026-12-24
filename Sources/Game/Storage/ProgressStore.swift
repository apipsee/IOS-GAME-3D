import Combine
import Foundation

struct PlayerProgress: Codable, Equatable, Sendable {
    var bestScore: Int = 0
    var totalCrystals: Int = 0
    var completedRuns: Int = 0
    var totalFlightSeconds: Double = 0
    var discoveredPlanets: [PlanetID] = []

    mutating func mergeRun(score: Int, crystals: Int, flightTime: Float, discoveries: [PlanetID]) {
        bestScore = max(bestScore, score)
        totalCrystals += crystals
        completedRuns += 1
        totalFlightSeconds += Double(max(0, flightTime))
        for planet in discoveries where !discoveredPlanets.contains(planet) {
            discoveredPlanets.append(planet)
        }
    }
}

@MainActor
final class ProgressStore: ObservableObject {
    @Published private(set) var progress: PlayerProgress
    private let defaults: UserDefaults
    private let key = "orbit_odyssey_progress_v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: key),
           let decoded = try? JSONDecoder().decode(PlayerProgress.self, from: data) {
            progress = decoded
        } else {
            progress = PlayerProgress()
        }
    }

    func recordRun(score: Int, crystals: Int, flightTime: Float, discoveries: [PlanetID]) {
        progress.mergeRun(score: score, crystals: crystals, flightTime: flightTime, discoveries: discoveries)
        persist()
    }

    func reset() {
        progress = PlayerProgress()
        defaults.removeObject(forKey: key)
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(progress) {
            defaults.set(data, forKey: key)
        }
    }
}
