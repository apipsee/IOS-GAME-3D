import Foundation
import simd

struct PlanetDefinition: Identifiable, Sendable {
    let id: PlanetID
    let name: String
    let subtitle: String
    let description: String
    let radius: Float
    let orbitRadius: Float
    let orbitalPeriod: Float
    let initialAngle: Float
    let axialTilt: Float
    let spinSpeed: Float
    let color: SIMD3<Float>
    let atmosphere: SIMD3<Float>
    let hasRings: Bool

    static let all: [PlanetDefinition] = [
        PlanetDefinition(
            id: .ember, name: "Ember", subtitle: "Volcanic frontier",
            description: "A scorched rocky world with iron-rich plains and rivers of molten silicate. Its extreme tides hide rare energy crystals beneath the crust.",
            radius: 12, orbitRadius: 105, orbitalPeriod: 74, initialAngle: 2.55,
            axialTilt: 0.14, spinSpeed: 0.075, color: [0.72, 0.19, 0.06], atmosphere: [1, 0.27, 0.05], hasRings: false),
        PlanetDefinition(
            id: .tides, name: "Tides", subtitle: "Ocean survivor",
            description: "Endless shallow oceans wrap this temperate world. Bioluminescent reefs trace the coasts and ancient orbital ruins remain in synchronous orbit.",
            radius: 15, orbitRadius: 175, orbitalPeriod: 112, initialAngle: -0.75,
            axialTilt: 0.31, spinSpeed: -0.055, color: [0.05, 0.35, 0.75], atmosphere: [0.1, 0.65, 1], hasRings: false),
        PlanetDefinition(
            id: .verdant, name: "Verdant", subtitle: "Living archive",
            description: "A lush terrestrial planet whose forests form a planet-scale nervous system. Scans suggest the oldest forests predate the star itself.",
            radius: 17, orbitRadius: 260, orbitalPeriod: 154, initialAngle: 1.25,
            axialTilt: 0.42, spinSpeed: 0.065, color: [0.1, 0.58, 0.27], atmosphere: [0.22, 1, 0.58], hasRings: false),
        PlanetDefinition(
            id: .azure, name: "Azure", subtitle: "Gas giant sentinel",
            description: "Bands of cyan methane and pearl cloud race around a hydrogen-helium giant. Its immense rings are scattered with ice and metallic debris.",
            radius: 27, orbitRadius: 365, orbitalPeriod: 210, initialAngle: -2.3,
            axialTilt: 0.12, spinSpeed: 0.09, color: [0.12, 0.48, 0.72], atmosphere: [0.15, 0.75, 1], hasRings: true),
        PlanetDefinition(
            id: .frost, name: "Frost", subtitle: "Outer enigma",
            description: "An ice-bound world at the edge of the system. A faint artificial thermal signature pulses beneath its southern polar cap.",
            radius: 19, orbitRadius: 485, orbitalPeriod: 276, initialAngle: 0.28,
            axialTilt: 0.55, spinSpeed: -0.04, color: [0.68, 0.82, 0.93], atmosphere: [0.66, 0.86, 1], hasRings: false)
    ]

    var uiColor: simd_float3 { color }
}
