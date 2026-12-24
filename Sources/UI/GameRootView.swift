import SwiftUI

struct GameRootView: View {
    @ObservedObject var game: FlightGame
    @State private var direction = CGPoint.zero
    @State private var boosting = false
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            FlightSceneView(game: game, direction: $direction, boosting: $boosting)
                .ignoresSafeArea()

            switch game.phase {
            case .menu:
                MainMenu(game: game)
            case .playing:
                FlightHUD(game: game, direction: $direction, boosting: $boosting)
            case .paused:
                FlightHUD(game: game, direction: $direction, boosting: $boosting)
                PauseMenu(game: game)
            case .gameOver:
                GameOverMenu(game: game)
            }
        }
        .preferredColorScheme(.dark)
        .statusBarHidden()
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { game.pause() }
        }
        .onChange(of: game.phase) { _, phase in
            if phase != .playing {
                direction = .zero
                boosting = false
            }
        }
    }
}

private struct GlassPanel<Content: View>: View {
    @ViewBuilder var content: () -> Content
    var body: some View {
        content()
            .padding(24)
            .background(.ultraThinMaterial.opacity(0.74), in: RoundedRectangle(cornerRadius: 24))
            .overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(Color.cyan.opacity(0.28), lineWidth: 1))
            .shadow(color: .black.opacity(0.4), radius: 24)
    }
}

struct MainMenu: View {
    @ObservedObject var game: FlightGame

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Text("ORBIT")
                .font(.system(size: 68, weight: .black, design: .rounded))
                .foregroundStyle(.white)
            Text("O D Y S S E Y")
                .font(.system(size: 20, weight: .semibold, design: .monospaced))
                .foregroundStyle(.cyan)
                .tracking(10)
            Text("Jelajahi. Pindai. Bertahan.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.7))

            Button {
                game.start()
            } label: {
                Label("MULAI MISI", systemImage: "play.fill")
                    .font(.headline)
                    .frame(maxWidth: 260)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .tint(.cyan)
            .controlSize(.large)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            LinearGradient(colors: [.black.opacity(0.18), .black.opacity(0.72)], startPoint: .top, endPoint: .bottom)
        )
    }
}

struct PauseMenu: View {
    @ObservedObject var game: FlightGame

    var body: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea()
            GlassPanel {
                VStack(spacing: 18) {
                    Text("MISI DIJEDA").font(.title2.bold()).foregroundStyle(.white)
                    Text("Skor \(game.score) · Kristal \(game.crystals)")
                        .font(.subheadline.monospacedDigit()).foregroundStyle(.white.opacity(0.7))
                    Button("LANJUTKAN") { game.resume() }
                        .buttonStyle(.borderedProminent).tint(.cyan)
                    Button("MENU UTAMA", role: .destructive) { game.returnToMenu() }
                        .buttonStyle(.bordered)
                }
            }
        }
    }
}

struct GameOverMenu: View {
    @ObservedObject var game: FlightGame

    var body: some View {
        ZStack {
            Color.black.opacity(0.72).ignoresSafeArea()
            GlassPanel {
                VStack(spacing: 18) {
                    Text("MISI BERAKHIR").font(.title2.bold()).foregroundStyle(.white)
                    Text("SKOR \(game.score)").font(.system(size: 36, weight: .black, design: .monospaced))
                        .foregroundStyle(.cyan)
                    Text("\(game.discoveredPlanets.count)/5 planet dipindai · \(game.crystals) kristal")
                        .foregroundStyle(.white.opacity(0.7))
                    Button("TERBANG LAGI") { game.start() }
                        .buttonStyle(.borderedProminent).tint(.cyan)
                    Button("MENU UTAMA") { game.returnToMenu() }
                        .buttonStyle(.bordered)
                }
            }
        }
    }
}

struct FlightHUD: View {
    @ObservedObject var game: FlightGame
    @Binding var direction: CGPoint
    @Binding var boosting: Bool

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 22) {
                Meter(label: "BATA BAKAR", value: game.fuel / 100, color: .green, text: "\(Int(game.fuel))%")
                Meter(label: "PERISAI", value: game.shield / 100, color: .cyan, text: "\(Int(game.shield))%")
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(Int(game.speed))").font(.system(size: 26, weight: .bold, design: .monospaced))
                    Text("m/s").font(.caption).foregroundStyle(.white.opacity(0.6))
                }
                Text("SCORE \(game.score)")
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundStyle(.yellow)
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)

            Spacer()

            HStack(alignment: .bottom) {
                VirtualJoystick(direction: $direction)
                    .padding(.leading, 24)
                    .padding(.bottom, 18)
                Spacer()
                VStack(spacing: 14) {
                    ThrottleSlider(value: $game.throttle)
                    HoldButton(title: "BOOST", systemImage: "bolt.fill", color: .orange) { boosting = $0 }
                }
                .padding(.trailing, 24)
                .padding(.bottom, 18)
            }
        }
    }
}

private struct Meter: View {
    let label: String
    let value: Float
    let color: Color
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(label).font(.system(size: 9, weight: .bold, design: .monospaced))
                Spacer()
                Text(text).font(.system(size: 10, weight: .bold, design: .monospaced))
            }
            .foregroundStyle(.white.opacity(0.78))
            ProgressView(value: value)
                .tint(color)
                .frame(width: 142)
        }
    }
}
