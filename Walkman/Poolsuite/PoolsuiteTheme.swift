import SwiftUI

/// Design language inspired by late-90s poolside radio culture:
/// cream paper, ink-black borders, hard offset shadows, flat saturated fills.
/// All colors are original and defined here; nothing is lifted from any app.
enum Poolsuite {
    enum Color {
        static let paper = SwiftUI.Color(hex: "F9F0E9")     // warm cream background
        static let cream = SwiftUI.Color(hex: "FAF4C6")     // pale sun yellow
        static let mint = SwiftUI.Color(hex: "BDEAE3")      // poolside mint
        static let mintDeep = SwiftUI.Color(hex: "A0E0D7")
        static let salmon = SwiftUI.Color(hex: "F7D5D5")    // washed coral
        static let salmonDeep = SwiftUI.Color(hex: "F3C5C5")
        static let sky = SwiftUI.Color(hex: "AFE5DD")
        static let ink = SwiftUI.Color(hex: "26292B")       // near-black ink
        static let inkSoft = SwiftUI.Color(hex: "3A3E41")
        static let onAir = SwiftUI.Color(hex: "E4572E")     // hot coral-red for ON AIR
        static let okGreen = SwiftUI.Color(hex: "3E7C4F")
    }

    enum Fonts {
        /// Heavy condensed-ish display face used for wordmarks. Uses a system
        /// design heavy weight; drop a bundled retro font in later if licensed.
        static func display(_ size: CGFloat) -> Font {
            .system(size: size, weight: .heavy, design: .default)
        }
        static func mono(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
            .system(size: size, weight: weight, design: .monospaced)
        }
        static func body(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
            .system(size: size, weight: weight, design: .rounded)
        }
    }

    enum Layout {
        static let borderWidth: CGFloat = 2.5
        static let corner: CGFloat = 14
        static let hardShadow: CGSize = CGSize(width: 4, height: 4)
    }
}

// MARK: - Shared building blocks

/// Hard-shadowed, ink-bordered panel — the core Poolsuite container.
struct PoolsuiteCard<Content: View>: View {
    var fill: SwiftUI.Color = .white
    var corner: CGFloat = Poolsuite.Layout.corner
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .background(fill)
            .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .stroke(Poolsuite.Color.ink, lineWidth: Poolsuite.Layout.borderWidth)
            )
            .shadow(color: Poolsuite.Color.ink, radius: 0, x: Poolsuite.Layout.hardShadow.width, y: Poolsuite.Layout.hardShadow.height)
    }
}

/// Chunky retro push button with hard shadow and press-in behavior.
struct PoolsuiteButtonStyle: ButtonStyle {
    var fill: SwiftUI.Color = .white
    var pressedFill: SwiftUI.Color = Poolsuite.Color.cream

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Poolsuite.Fonts.mono(14))
            .foregroundStyle(Poolsuite.Color.ink)
            .padding(.vertical, 12)
            .padding(.horizontal, 18)
            .background(configuration.isPressed ? pressedFill : fill)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Poolsuite.Color.ink, lineWidth: Poolsuite.Layout.borderWidth)
            )
            .offset(x: configuration.isPressed ? 3 : 0, y: configuration.isPressed ? 3 : 0)
            .shadow(color: Poolsuite.Color.ink, radius: 0,
                    x: configuration.isPressed ? 1 : 4,
                    y: configuration.isPressed ? 1 : 4)
            .animation(.easeOut(duration: 0.08), value: configuration.isPressed)
    }
}

/// Small red "ON AIR" pill with a pulsing dot.
struct OnAirBadge: View {
    var live: Bool
    @State private var pulse = false

    var body: some View {
        HStack(spacing: 7) {
            Circle()
                .fill(live ? Poolsuite.Color.onAir : Poolsuite.Color.ink.opacity(0.35))
                .frame(width: 9, height: 9)
                .scaleEffect(pulse && live ? 1.35 : 1)
                .opacity(pulse && live ? 0.75 : 1)
                .animation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true), value: pulse)
            Text(live ? "ON AIR" : "OFF AIR")
                .font(Poolsuite.Fonts.mono(11))
                .tracking(1.5)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(live ? Poolsuite.Color.cream : SwiftUI.Color.white)
        .clipShape(Capsule())
        .overlay(Capsule().stroke(Poolsuite.Color.ink, lineWidth: 2))
        .foregroundStyle(Poolsuite.Color.ink)
        .onAppear { pulse = true }
    }
}

/// Horizontally scrolling marquee for long now-playing strings.
struct MarqueeText: View {
    let text: String
    var font: Font = Poolsuite.Fonts.mono(13)
    var color: SwiftUI.Color = Poolsuite.Color.ink

    @State private var textWidth: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            let span = textWidth + 48
            let needsScroll = textWidth > geo.size.width
            TimelineView(.animation(minimumInterval: 1 / 30, paused: !needsScroll)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                let cycle = max(Double(span) / 60.0, 4) // ~60 pt/s scroll speed
                let progress = CGFloat((t.truncatingRemainder(dividingBy: cycle)) / cycle)
                HStack(spacing: 48) {
                    Text(text).font(font).foregroundStyle(color).fixedSize()
                    if needsScroll {
                        Text(text).font(font).foregroundStyle(color).fixedSize()
                    }
                }
                .offset(x: needsScroll ? -progress * span : 0)
            }
            .clipped()
            .background(
                Text(text)
                    .font(font)
                    .fixedSize()
                    .hidden()
                    .background(GeometryReader { t in
                        Color.clear.preference(key: MarqueeWidthKey.self, value: t.size.width)
                    })
            )
            .onPreferenceChange(MarqueeWidthKey.self) { textWidth = $0 }
        }
        .frame(height: 20)
    }
}

private struct MarqueeWidthKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

/// Dotted paper backdrop — subtle halftone dots over the cream base.
struct PaperBackground: View {
    var body: some View {
        ZStack {
            Poolsuite.Color.paper.ignoresSafeArea()
            Canvas { context, size in
                let spacing: CGFloat = 22
                var x: CGFloat = spacing / 2
                while x < size.width {
                    var y: CGFloat = spacing / 2
                    while y < size.height {
                        let rect = CGRect(x: x - 1.1, y: y - 1.1, width: 2.2, height: 2.2)
                        context.fill(Path(ellipseIn: rect), with: .color(Poolsuite.Color.ink.opacity(0.07)))
                        y += spacing
                    }
                    x += spacing
                }
            }
            .ignoresSafeArea()
        }
    }
}

/// Tiny palm-frond glyph drawn with paths (original artwork).
struct PalmGlyph: View {
    var color: SwiftUI.Color = Poolsuite.Color.ink
    var body: some View {
        Canvas { context, size in
            let w = size.width, h = size.height
            // trunk
            var trunk = Path()
            trunk.move(to: CGPoint(x: w * 0.46, y: h))
            trunk.addQuadCurve(to: CGPoint(x: w * 0.54, y: h * 0.42), control: CGPoint(x: w * 0.42, y: h * 0.72))
            context.stroke(trunk, with: .color(color), style: StrokeStyle(lineWidth: w * 0.075, lineCap: .round))
            // fronds
            let fronds: [(CGPoint, CGPoint, CGPoint)] = [
                (CGPoint(x: w * 0.5, y: h * 0.4), CGPoint(x: w * 0.18, y: h * 0.34), CGPoint(x: w * 0.06, y: h * 0.2)),
                (CGPoint(x: w * 0.5, y: h * 0.4), CGPoint(x: w * 0.34, y: h * 0.22), CGPoint(x: w * 0.3, y: h * 0.06)),
                (CGPoint(x: w * 0.52, y: h * 0.4), CGPoint(x: w * 0.5, y: h * 0.18), CGPoint(x: w * 0.55, y: h * 0.03)),
                (CGPoint(x: w * 0.54, y: h * 0.4), CGPoint(x: w * 0.68, y: h * 0.22), CGPoint(x: w * 0.72, y: h * 0.06)),
                (CGPoint(x: w * 0.55, y: h * 0.42), CGPoint(x: w * 0.84, y: h * 0.33), CGPoint(x: w * 0.95, y: h * 0.18))
            ]
            for (start, ctrl, end) in fronds {
                var frond = Path()
                frond.move(to: start)
                frond.addQuadCurve(to: end, control: ctrl)
                context.stroke(frond, with: .color(color), style: StrokeStyle(lineWidth: w * 0.07, lineCap: .round))
            }
            // coconut dots
            for dx in [-0.09, 0.02, 0.12] {
                let rect = CGRect(x: w * (0.5 + dx) - w * 0.035, y: h * 0.42, width: w * 0.07, height: w * 0.07)
                context.fill(Path(ellipseIn: rect), with: .color(color))
            }
        }
    }
}