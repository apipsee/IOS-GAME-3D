import SwiftUI

struct VirtualJoystick: View {
    @Binding var direction: CGPoint
    var size: CGFloat = 116

    @State private var drag = CGPoint.zero

    var body: some View {
        ZStack {
            Circle().strokeBorder(Color.white.opacity(0.26), lineWidth: 1.5)
            Circle().fill(Color.white.opacity(0.035))
            Circle()
                .fill(Color.cyan.opacity(0.78))
                .overlay(Circle().stroke(Color.white.opacity(0.75), lineWidth: 1))
                .frame(width: 44, height: 44)
                .shadow(color: .cyan.opacity(0.45), radius: 10)
                .offset(x: drag.x, y: drag.y)
        }
        .frame(width: size, height: size)
        .contentShape(Circle())
        .accessibilityLabel("Joystick arah penerbangan")
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    let radius = size * 0.31
                    let length = max(0.001, hypot(value.location.x, value.location.y))
                    let scale = min(1, radius / length)
                    drag = CGPoint(x: value.location.x * scale, y: value.location.y * scale)
                    direction = CGPoint(x: drag.x / radius, y: drag.y / radius)
                }
                .onEnded { _ in
                    drag = .zero
                    direction = .zero
                }
        )
    }
}

struct HoldButton: View {
    let title: String
    let systemImage: String
    let color: Color
    let onChange: (Bool) -> Void

    @State private var held = false

    var body: some View {
        ZStack {
            Circle().fill(color.opacity(held ? 0.48 : 0.17))
            Circle().strokeBorder(color.opacity(held ? 1 : 0.55), lineWidth: 2)
            VStack(spacing: 3) {
                Image(systemName: systemImage).font(.system(size: 21, weight: .bold))
                Text(title).font(.system(size: 9, weight: .bold, design: .monospaced))
            }
            .foregroundStyle(color)
        }
        .frame(width: 76, height: 76)
        .contentShape(Circle())
        .accessibilityLabel(title)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in setHeld(true) }
                .onEnded { _ in setHeld(false) }
        )
    }

    private func setHeld(_ value: Bool) {
        guard held != value else { return }
        held = value
        onChange(value)
    }
}

struct ThrottleSlider: View {
    @Binding var value: Float

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("THRUST").font(.system(size: 9, weight: .bold, design: .monospaced))
            Slider(value: $value, in: 0...1)
                .tint(.cyan)
                .frame(width: 146)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial.opacity(0.5), in: RoundedRectangle(cornerRadius: 12))
        .accessibilityLabel("Pengaturan kecepatan")
    }
}
