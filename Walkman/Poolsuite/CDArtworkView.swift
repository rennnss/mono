import SwiftUI

/// Spinning compact disc drawn entirely with SwiftUI shapes.
/// Original vector recreation — no bitmap assets required.
struct CDArtworkView: View {
    var isSpinning: Bool
    var tint: Color = Poolsuite.Color.mint
    var diameter: CGFloat = 240

    @State private var rotation: Double = 0

    var body: some View {
        ZStack {
            // Disc body
            Circle()
                .fill(
                    AngularGradient(
                        colors: [
                            Color(white: 0.92), Color(white: 0.75), Color(white: 0.96),
                            Color(white: 0.70), Color(white: 0.92), Color(white: 0.78), Color(white: 0.92)
                        ],
                        center: .center
                    )
                )
                .overlay(Circle().stroke(Poolsuite.Color.ink, lineWidth: 3))

            // Groove rings
            ForEach([0.86, 0.70, 0.54], id: \.self) { scale in
                Circle()
                    .stroke(Poolsuite.Color.ink.opacity(0.28), lineWidth: 1.2)
                    .scaleEffect(scale)
            }

            // Colored label ring
            Circle()
                .fill(tint)
                .frame(width: diameter * 0.42, height: diameter * 0.42)
                .overlay(Circle().stroke(Poolsuite.Color.ink, lineWidth: 2.5))

            // Hub
            Circle()
                .fill(Poolsuite.Color.paper)
                .frame(width: diameter * 0.16, height: diameter * 0.16)
                .overlay(Circle().stroke(Poolsuite.Color.ink, lineWidth: 2.5))
            Circle()
                .fill(Poolsuite.Color.ink)
                .frame(width: diameter * 0.045, height: diameter * 0.045)
        }
        .frame(width: diameter, height: diameter)
        .rotationEffect(.degrees(rotation))
        .shadow(color: Poolsuite.Color.ink.opacity(0.35), radius: 0, x: 5, y: 5)
        .onAppear { startIfNeeded() }
        .onChange(of: isSpinning) { _, spinning in
            if spinning { startSpin() }
        }
        .accessibilityLabel(isSpinning ? "Spinning CD, now playing" : "Paused CD")
    }

    private func startIfNeeded() {
        if isSpinning { startSpin() }
    }

    private func startSpin() {
        withAnimation(.linear(duration: 1.6).repeatForever(autoreverses: false)) {
            rotation += 360
        }
    }
}
