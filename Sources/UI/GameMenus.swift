import SwiftUI

struct GlassPanel<Content: View>: View {
    @ViewBuilder var content: () -> Content
    var body: some View {
        content()
            .padding(24)
            .background(.ultraThinMaterial.opacity(0.76), in: RoundedRectangle(cornerRadius: 24))
            .overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(Color.cyan.opacity(0.3), lineWidth: 1))
            .shadow(color: .black.opacity(0.45), radius: 24)
    }
}

struct MainMenu: View {
    @ObservedObject var game: FlightGame
    @ObservedObject var progress: ProgressStore

    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 40) {
                VStack(alignment: .leading, spacing: 8) {
                    Spacer()
                    Text("ORBIT")
                        .font(.system(size: 72, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                    Text("O D Y S S E Y")
                        .font(.system(size: 18, weight: .semibold, design: .monospaced))
                        .foregroundStyle(.cyan)
                        .tracking(8)
                    Text("Jelajahi. Pindai. Bertahan.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.72))
                    Spacer()
                }
                .frame(maxWidth: 420, alignment: .leading)

                Spacer(minLength: 12)

                GlassPanel {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("ARSIP EKSPEDISI")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundStyle(.cyan)
                        HStack(spacing: 28) {
                            stat("REKOR", "\(progress.progress.bestScore)")
                            stat("KRISTAL", "\(progress.progress.totalCrystals)")
                            stat("MISI", "\(progress.progress.completedRuns)")
                        }
                        planetProgress
                        Button {
                            game.start()
                        } label: {
                            Label("MULAI MISI", systemImage: "play.fill")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.cyan)
                        .controlSize(.large)
                        .accessibilityLabel("Mulai misi baru")
                    }
                }
                .frame(maxWidth: 330)
            }
            .padding(geometry.size.width < 700 ? 24 : 48)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(
            LinearGradient(colors: [.black.opacity(0.12), .black.opacity(0.74)], startPoint: .top, endPoint: .bottom)
        )
    }

    private var planetProgress: some View {
        HStack(spacing: 10) {
            ForEach(PlanetDefinition.all) { planet in
                Circle()
                    .fill(Color(red: Double(planet.color.x), green: Double(planet.color.y), blue: Double(planet.color.z)).opacity(progress.progress.discoveredPlanets.contains(planet.id) ? 1 : 0.16))
                    .frame(width: 15, height: 15)
                    .overlay(Circle().strokeBorder(.white.opacity(0.35), lineWidth: 1))
                    .accessibilityLabel("\(planet.name) \(progress.progress.discoveredPlanets.contains(planet.id) ? "sudah dipindai" : "belum dipindai")")
            }
            Spacer()
            Text("\(progress.progress.discoveredPlanets.count)/5")
                .font(.caption.monospacedDigit()).foregroundStyle(.white.opacity(0.65))
        }
    }

    private func stat(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value).font(.system(size: 21, weight: .bold, design: .monospaced)).foregroundStyle(.white)
            Text(title).font(.system(size: 8, weight: .bold, design: .monospaced)).foregroundStyle(.white.opacity(0.5))
        }
    }
}

struct PauseMenu: View {
    @ObservedObject var game: FlightGame

    var body: some View {
        ZStack {
            Color.black.opacity(0.62).ignoresSafeArea()
            GlassPanel {
                VStack(spacing: 18) {
                    Text("MISI DIJEDA").font(.title2.bold()).foregroundStyle(.white)
                    Text("Skor \(game.score) · Kristal \(game.crystals)")
                        .font(.subheadline.monospacedDigit()).foregroundStyle(.white.opacity(0.72))
                    Button("LANJUTKAN") { game.resume() }
                        .buttonStyle(.borderedProminent).tint(.cyan)
                    Button("SIMPAN & MENU UTAMA", role: .destructive) { game.returnToMenu() }
                        .buttonStyle(.bordered)
                }
                .frame(maxWidth: 300)
            }
        }
    }
}

struct GameOverMenu: View {
    @ObservedObject var game: FlightGame
    @ObservedObject var progress: ProgressStore

    var body: some View {
        ZStack {
            Color.black.opacity(0.74).ignoresSafeArea()
            GlassPanel {
                VStack(spacing: 14) {
                    Text("MISI BERAKHIR").font(.title2.bold()).foregroundStyle(.white)
                    Text("SKOR \(game.score)")
                        .font(.system(size: 34, weight: .black, design: .monospaced))
                        .foregroundStyle(.cyan)
                    Text("\(game.discoveredPlanets.count)/5 planet · \(game.crystals) kristal · \(time(game.flightTime))")
                        .foregroundStyle(.white.opacity(0.72))
                    Text("REKOR TERBAIK  \(progress.progress.bestScore)")
                        .font(.caption.monospacedDigit()).foregroundStyle(.yellow)
                    HStack(spacing: 12) {
                        Button("TERBANG LAGI") { game.start() }
                            .buttonStyle(.borderedProminent).tint(.cyan)
                        Button("MENU UTAMA") { game.returnToMenu() }
                            .buttonStyle(.bordered)
                    }
                }
                .frame(maxWidth: 390)
            }
        }
    }

    private func time(_ seconds: Float) -> String {
        String(format: "%02d:%02d", Int(seconds) / 60, Int(seconds) % 60)
    }
}
