import XCTest
@testable import OrbitOdyssey

@MainActor
final class FlightGameTests: XCTestCase {
    func testStartResetsRunAndCollisionCanEndIt() {
        let game = FlightGame()
        game.start()
        game.applyCollision()
        game.applyCollision()
        game.applyCollision()
        game.applyCollision()
        game.applyCollision()
        XCTAssertEqual(game.shield, 0)
        XCTAssertEqual(game.phase, .gameOver)
    }

    func testDiscoveryAwardsPointsOnlyOnce() {
        let game = FlightGame()
        game.start()
        game.discover(.ember)
        game.discover(.ember)
        XCTAssertEqual(game.score, 250)
        XCTAssertEqual(game.discoveredPlanets, [.ember])
    }

    func testScanProgressClampsAndFuelPickupScores() {
        let game = FlightGame()
        game.start()
        game.updateScan(target: .tides, progress: -1)
        XCTAssertEqual(game.scanProgress, 0)
        game.updateScan(target: .tides, progress: 3)
        XCTAssertEqual(game.scanProgress, 1)
        game.addFuel(22)
        XCTAssertEqual(game.crystals, 1)
        XCTAssertEqual(game.score, 50)
        XCTAssertEqual(game.flightTime, 0)
    }

    func testFuelCollisionClampAndPause() {
        let game = FlightGame()
        game.start()
        game.addFuel(100)
        XCTAssertEqual(game.fuel, 100)
        game.pause()
        game.update(deltaTime: 10, boosting: true)
        XCTAssertEqual(game.fuel, 100)
        XCTAssertEqual(game.phase, .paused)
    }
}
