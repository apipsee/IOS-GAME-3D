import Foundation
import simd

/// Shared flight state. Rendering owns entity transforms; this owns rules and HUD state.
@MainActor
final class FlightGame: ObservableObject {
    enum Phase: Equatable {
        case menu
        case playing
        case paused
        case gameOver
    }

    struct RadarContact: Identifiable {
        enum Kind: Hashable { case planet, crystal, asteroid }
        let id = UUID()
        let x: Float
        let y: Float
        let kind: Kind
    }

    @Published private(set) var phase: Phase = .menu
    @Published var throttle: Float = 0.35
    @Published private(set) var fuel: Float = 100
    @Published private(set) var shield: Float = 100
    @Published private(set) var speed: Float = 0
    @Published private(set) var score: Int = 0
    @Published private(set) var crystals: Int = 0
    @Published private(set) var flightTime: Float = 0
    @Published private(set) var planetInfo: PlanetID?
    @Published private(set) var discoveredPlanets: [PlanetID] = []
    @Published private(set) var scanTarget: PlanetID?
    @Published private(set) var scanProgress: Float = 0
    @Published private(set) var message: String?
    @Published private(set) var radarContacts: [RadarContact] = []

    var isBoosting = false
    private var messageTask: Task<Void, Never>?

    func start() {
        fuel = 100
        shield = 100
        score = 0
        crystals = 0
        flightTime = 0
        planetInfo = nil
        discoveredPlanets = []
        throttle = 0.35
        scanProgress = 0
        scanTarget = nil
        radarContacts = []
        message = nil
        phase = .playing
    }

    func pause() {
        guard phase == .playing else { return }
        isBoosting = false
        phase = .paused
    }

    func resume() {
        guard phase == .paused else { return }
        phase = .playing
    }

    func returnToMenu() {
        isBoosting = false
        phase = .menu
    }

    func endRun() {
        guard phase == .playing || phase == .paused else { return }
        isBoosting = false
        phase = .gameOver
    }

    func setSpeed(_ value: Float) {
        speed = value
    }

    func update(deltaTime dt: Float, boosting: Bool) {
        guard phase == .playing else { return }
        flightTime += dt
        let drain = (0.65 + throttle * 1.15 + (boosting ? 2.1 : 0)) * dt
        fuel = max(0, fuel - drain)
        if fuel <= 0 { endRun() }
    }

    func addFuel(_ amount: Float) {
        fuel = min(100, fuel + amount)
        crystals += 1
        score += 50
    }

    func applyCollision() {
        shield = max(0, shield - 20)
        if shield <= 0 { endRun() }
    }

    func discover(_ planet: PlanetID, points: Int = 250) {
        guard !discoveredPlanets.contains(planet) else { return }
        discoveredPlanets.append(planet)
        score += points
        planetInfo = planet
        let name = PlanetDefinition.all.first { $0.id == planet }?.name ?? planet.rawValue.capitalized
        showMessage("PLANET BARU: \(name.uppercased())  +\(points)")
    }

    func updateScan(target: PlanetID?, progress: Float) {
        scanTarget = target
        scanProgress = max(0, min(1, progress))
    }

    func updateRadarContacts(_ contacts: [RadarContact]) {
        radarContacts = contacts
    }

    func dismissPlanetInfo() { planetInfo = nil }

    func showMessage(_ text: String) {
        messageTask?.cancel()
        message = text
        messageTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(2.6))
            guard !Task.isCancelled else { return }
            self?.message = nil
        }
    }
}
