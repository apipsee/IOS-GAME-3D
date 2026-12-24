import Foundation

/// Stable identifiers also serve as save-file keys.
enum PlanetID: String, Codable, CaseIterable, Identifiable, Sendable {
    case ember
    case tides
    case verdant
    case azure
    case frost

    var id: String { rawValue }
}
