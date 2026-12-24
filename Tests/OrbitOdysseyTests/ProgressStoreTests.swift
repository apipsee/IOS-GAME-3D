import Foundation
import XCTest
@testable import OrbitOdyssey

@MainActor
final class ProgressStoreTests: XCTestCase {
    func testPersistsBestScoreCrystalsAndUniquePlanets() {
        let suiteName = "OrbitOdysseyTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = ProgressStore(defaults: defaults)
        store.recordRun(score: 400, crystals: 3, flightTime: 42, discoveries: [.ember, .tides])
        store.recordRun(score: 250, crystals: 2, flightTime: 18, discoveries: [.tides, .frost])

        XCTAssertEqual(store.progress.bestScore, 400)
        XCTAssertEqual(store.progress.totalCrystals, 5)
        XCTAssertEqual(store.progress.completedRuns, 2)
        XCTAssertEqual(store.progress.totalFlightSeconds, 60)
        XCTAssertEqual(store.progress.discoveredPlanets, [.ember, .tides, .frost])

        let reloaded = ProgressStore(defaults: defaults)
        XCTAssertEqual(reloaded.progress, store.progress)
    }
}
