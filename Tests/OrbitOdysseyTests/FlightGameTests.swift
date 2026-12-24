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
