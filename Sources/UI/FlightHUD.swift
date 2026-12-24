import SwiftUI

struct FlightHUD: View {
    @ObservedObject var game: FlightGame
    @Binding var direction: CGPoint
    @Binding var boosting: Bool

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                VStack(spacing: 0) {
                    HStack(spacing: geometry.size.width < 700 ? 12 : 22) {
                        Button { game.pause() } label: {
                            Image(systemName: "pause.fill")
                                .font(.system(size: 15, weight: .bold))
                                .frame(width: 38, height: 34)
                                .background(.black.opacity(0.42), in: RoundedRectangle(cornerRadius: 10))
                        }
                        .accessibilityLabel("Jeda permainan")
                        Meter(label: "BAHAN BAKAR", value: game.fuel / 100, color: game.fuel < 25 ? .red : .green, text: "\(Int(game.fuel))%")
                        Meter(label: "PERISAI", value: game.shield / 100, color: game.shield < 30 ? .red : .cyan, text: "\(Int(game.shield))%")
                        Spacer(minLength: 4)
                        HStack(spacing: 18) {
                            readout("KECEPATAN", "\(Int(game.speed)) m/s")
                            readout("KRISTAL", "\(game.crystals)")
                            readout("SKOR", "\(game.score)")
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 8)

                    Spacer()

                    HStack(alignment: .bottom) {
                        VirtualJoystick(direction: $direction)
                            .padding(.leading, 22)
                            .padding(.bottom, 16)
                        Spacer()
                        VStack(spacing: 8) {
                            RadarView(contacts: game.radarContacts)
                                .frame(width: 94, height: 94)
                                .padding(.bottom, 5)
                        }
                        Spacer()
                        VStack(spacing: 12) {
                            ThrottleSlider(value: $game.throttle)
                            HoldButton(title: "BOOST", systemImage: "bolt.fill", color: .orange) { boosting = $0 }
                                .accessibilityLabel("Tahan untuk boost")
                        }
                        .padding(.trailing, 22)
                        .padding(.bottom, 16)
                    }
                }

                if let target = game.scanTarget {
                    ScanReadout(planet: target, progress: game.scanProgress)
                        .padding(.top, 54)
                }

                if let planet = game.planetInfo, let definition = PlanetDefinition.all.first(where: { $0.id == planet }) {
                    PlanetInfoCard(definition: definition) { game.dismissPlanetInfo() }
                        .frame(maxWidth: 285, alignment: .trailing)
                        .padding(.trailing, 18)
                        .padding(.top, 56)
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                }

                if let message = game.message {
                    Text(message)
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(.black.opacity(0.64), in: Capsule())
                        .overlay(Capsule().strokeBorder(.cyan.opacity(0.35)))
                        .padding(.top, 98)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.18), value: game.scanTarget)
            .animation(.easeInOut(duration: 0.18), value: game.planetInfo)
        }
    }

    private func readout(_ title: String, _ value: String) -> some View {
        VStack(alignment: .trailing, spacing: 2) {
            Text(value).font(.system(size: 17, weight: .bold, design: .monospaced)).foregroundStyle(.white)
            Text(title).font(.system(size: 8, weight: .bold, design: .monospaced)).foregroundStyle(.white.opacity(0.55))
        }
    }
}

private struct Meter: View {
    let label: String
    let value: Float
    let color: Color
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Text(label).font(.system(size: 8, weight: .bold, design: .monospaced))
                Text(text).font(.system(size: 9, weight: .bold, design: .monospaced))
            }
            .foregroundStyle(.white.opacity(0.8))
            ProgressView(value: max(0, min(1, value)))
                .tint(color)
                .frame(minWidth: 70, maxWidth: 142)
        }
    }
}

private struct ScanReadout: View {
    let planet: PlanetID
    let progress: Float

    var body: some View {
        let definition = PlanetDefinition.all.first { $0.id == planet }
        VStack(spacing: 6) {
            Text("MEMINDAI  \(definition?.name.uppercased() ?? planet.rawValue.uppercased())")
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundStyle(.cyan)
            ProgressView(value: progress)
                .tint(.cyan)
                .frame(width: 180)
            Text("DEKATI PLANET · JAGA JARAK")
                .font(.system(size: 7, weight: .bold, design: .monospaced))
                .foregroundStyle(.white.opacity(0.5))
        }
        .padding(10)
        .background(.black.opacity(0.48), in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct PlanetInfoCard: View {
    let definition: PlanetDefinition
    let dismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Circle()
                    .fill(Color(red: Double(definition.color.x), green: Double(definition.color.y), blue: Double(definition.color.z)))
                    .frame(width: 20, height: 20)
                    .shadow(color: .cyan, radius: 8)
                Text(definition.name.uppercased()).font(.title3.bold()).foregroundStyle(.white)
                Spacer()
                Button(action: dismiss) {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(.white.opacity(0.65))
                }
                .buttonStyle(.borderless)
                .accessibilityLabel("Tutup informasi planet")
            }
            Text(definition.subtitle.uppercased())
                .font(.system(size: 8, weight: .bold, design: .monospaced)).foregroundStyle(.cyan)
            Text(definition.description)
                .font(.caption).foregroundStyle(.white.opacity(0.78)).lineLimit(5)
            Label("DATA ARSIP +250", systemImage: "checkmark.seal.fill")
                .font(.system(size: 9, weight: .bold, design: .monospaced)).foregroundStyle(.yellow)
        }
        .padding(14)
        .background(.black.opacity(0.68), in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(.cyan.opacity(0.3)))
    }
}

private struct RadarView: View {
    let contacts: [FlightGame.RadarContact.Kind: [FlightGame.RadarContact]] = [:]

    init(contacts: [FlightGame.RadarContact]) {
        self.contacts = Dictionary(grouping: contacts, by: \\.kind)
    }

    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = min(size.width, size.height) / 2 - 3
            let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
            context.fill(Path(ellipseIn: rect), with: .color(.black.opacity(0.46)))
            context.stroke(Path(ellipseIn: rect), with: .color(.cyan.opacity(0.45)), lineWidth: 1)
            for ratio in [0.33, 0.66] {
                let inner = radius * ratio
                let circle = CGRect(x: center.x - inner, y: center.y - inner, width: inner * 2, height: inner * 2)
                context.stroke(Path(ellipseIn: circle), with: .color(.cyan.opacity(0.13)), lineWidth: 0.6)
            }
            context.stroke(Path { p in
                p.move(to: CGPoint(x: center.x, y: center.y - radius))
                p.move(to: CGPoint(x: center.x, y: center.y + radius))
                p.move(to: CGPoint(x: center.x - radius, y: center.y))
                p.move(to: CGPoint(x: center.x + radius, y: center.y))
            }, with: .color(.cyan.opacity(0.13)), lineWidth: 0.6)

            func draw(_ list: [FlightGame.RadarContact], color: Color, dot: CGFloat) {
                for contact in list {
                    let point = CGPoint(x: center.x + CGFloat(contact.x) * radius,
                                        y: center.y + CGFloat(contact.y) * radius)
                    let rect = CGRect(x: point.x - dot / 2, y: point.y - dot / 2, width: dot, height: dot)
                    context.fill(Path(ellipseIn: rect), with: .color(color))
                }
            }
            draw(contacts[.asteroid] ?? [], color: .orange, dot: 2.3)
            draw(contacts[.crystal] ?? [], color: .green, dot: 2.5)
            draw(contacts[.planet] ?? [], color: .cyan, dot: 3.5)
            context.fill(Path { p in
                p.move(to: CGPoint(x: center.x, y: center.y - 4))
                p.move(to: CGPoint(x: center.x - 3, y: center.y + 3))
                p.move(to: CGPoint(x: center.x + 3, y: center.y + 3))
                p.closeSubpath()
            }, with: .color(.white))
        }
        .overlay(Circle().strokeBorder(.cyan.opacity(0.18), lineWidth: 1))
        .accessibilityLabel("Radar: \(contacts[.planet]?.count ?? 0) planet, \(contacts[.crystal]?.count ?? 0) kristal, \(contacts[.asteroid]?.count ?? 0) asteroid")
    }
}
