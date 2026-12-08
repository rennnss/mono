import SwiftUI
import AudioToolbox

// MARK: - Palette (design tokens, section 3 of the spec)

enum PoolsuiteSkin: String, CaseIterable {
    case cream, mint, night

    var title: String {
        switch self {
        case .cream: return "CREAM"
        case .mint:  return "MINT"
        case .night: return "NIGHT"
        }
    }
}

struct PoolsuitePalette {
    let background: Color      // page background
    let dots: Color            // halftone dot colour on background
    let ink: Color             // borders + foreground
    let inkMuted: Color        // inactive labels, captions
    let panel: Color           // TV panel / LCD fill (dark)
    let panelEdge: Color       // panel inner border
    let panelText: Color       // text on dark panels
    let accent: Color          // teal — active play fill, vinyl label
    let accentDeep: Color      // darker teal for bevels
    let pressed: Color         // pressed button/tab fill
    let film: Color            // film-edge orange
    let logoTeal: Color        // script "fm" teal
    let hairline: Color

    static let led = Color(hex: "7CFF00")
    static let ledDim = Color(hex: "3A4A33")
}

enum Skins {
    static let cream = PoolsuitePalette(
        background: Color(hex: "F7E9E4"),
        dots: Color(hex: "E9D9D3"),
        ink: .black,
        inkMuted: Color(hex: "8A7F7B"),
        panel: Color(hex: "0B0B0B"),
        panelEdge: Color(hex: "2E2E2E"),
        panelText: .white,
        accent: Color(hex: "A9E3E6"),
        accentDeep: Color(hex: "7FC9CE"),
        pressed: Color(hex: "E8DEDA"),
        film: Color(hex: "E8A33D"),
        logoTeal: Color(hex: "46B8B0"),
        hairline: Color.black.opacity(0.15)
    )
    static let mint = PoolsuitePalette(
        background: Color(hex: "E2EEE6"),
        dots: Color(hex: "D0E0D5"),
        ink: Color(hex: "101D15"),
        inkMuted: Color(hex: "6E7F74"),
        panel: Color(hex: "0B1410"),
        panelEdge: Color(hex: "274033"),
        panelText: Color(hex: "E8F5EC"),
        accent: Color(hex: "A9E3E6"),
        accentDeep: Color(hex: "7FC9CE"),
        pressed: Color(hex: "CFE2D6"),
        film: Color(hex: "E8A33D"),
        logoTeal: Color(hex: "2E9E96"),
        hairline: Color(hex: "101D15").opacity(0.16)
    )
    static let night = PoolsuitePalette(
        background: Color(hex: "161513"),
        dots: Color(hex: "211F1C"),
        ink: Color(hex: "EDE6DA"),
        inkMuted: Color(hex: "8E867B"),
        panel: Color(hex: "050505"),
        panelEdge: Color(hex: "3A3733"),
        panelText: Color(hex: "EDE6DA"),
        accent: Color(hex: "A9E3E6"),
        accentDeep: Color(hex: "7FC9CE"),
        pressed: Color(hex: "2A2724"),
        film: Color(hex: "E8A33D"),
        logoTeal: Color(hex: "46B8B0"),
        hairline: Color(hex: "EDE6DA").opacity(0.16)
    )
}

/// Active skin. Root view sets `Poolsuite.skin` and re-ids its content.
enum Poolsuite {
    static var skin: PoolsuiteSkin = .cream
    static var pal: PoolsuitePalette {
        switch skin {
        case .cream: return Skins.cream
        case .mint:  return Skins.mint
        case .night: return Skins.night
        }
    }

    enum Fonts {
        /// Pixel UI face (Silkscreen, OFL).
        static func pixel(_ size: CGFloat, bold: Bool = false) -> Font {
            .custom(bold ? "Silkscreen-Bold" : "Silkscreen-Regular", size: size)
        }
        /// Pixel-serif display face for screen titles.
        static func display(_ size: CGFloat) -> Font {
            .custom("UnifrakturMaguntia", size: size)
        }
        /// Script face for the "fm" wordmark tail (iOS system font).
        static func script(_ size: CGFloat) -> Font {
            .custom("Snell Roundhand", size: size)
        }
    }

    enum Layout {
        static let border: CGFloat = 2
        static let radius: CGFloat = 4
        static let panelRadius: CGFloat = 6
        static let margin: CGFloat = 20
        static let gap: CGFloat = 10
        /// Cap for the centred content column on wide screens (iPad/landscape).
        static let contentMaxWidth: CGFloat = 560
    }

    // MARK: Feedback (click + haptic)
    private static func flag(_ key: String, defaultValue: Bool = true) -> Bool {
        UserDefaults.standard.object(forKey: key) == nil ? defaultValue : UserDefaults.standard.bool(forKey: key)
    }
    static func click() {
        guard flag("poolsuite.sfx") else { return }
        AudioServicesPlaySystemSound(1104) // short tap/tock
    }
    static func haptic() {
        guard flag("poolsuite.haptics") else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
    static func interact() { click(); haptic() }
}

// MARK: - Backgrounds & overlays

/// Page background with the low-contrast halftone dot grid.
struct PaperBackground: View {
    var body: some View {
        ZStack {
            Poolsuite.pal.background.ignoresSafeArea()
            Canvas { context, size in
                let spacing: CGFloat = 16
                var x = spacing / 2
                while x < size.width {
                    var y = spacing / 2
                    while y < size.height {
                        let r = CGRect(x: x - 0.9, y: y - 0.9, width: 1.8, height: 1.8)
                        context.fill(Path(ellipseIn: r), with: .color(Poolsuite.pal.dots))
                        y += spacing
                    }
                    x += spacing
                }
            }
            .ignoresSafeArea()
        }
    }
}

/// 2x2 ordered-dither overlay for dark panels, ~8–10% white.
struct DitherOverlay: View {
    var opacity: Double = 0.09
    var body: some View {
        Canvas { context, size in
            let cell: CGFloat = 2
            var row = 0
            var y: CGFloat = 0
            while y < size.height {
                var col = 0
                var x: CGFloat = 0
                while x < size.width {
                    if (row + col) % 2 == 0 {
                        context.fill(Path(CGRect(x: x, y: y, width: cell, height: cell)),
                                     with: .color(.white.opacity(opacity)))
                    }
                    col += 1
                    x += cell
                }
                row += 1
                y += cell
            }
        }
        .allowsHitTesting(false)
    }
}

/// Hairline divider (ink @ 15–16%).
struct Hairline: View {
    var body: some View {
        Rectangle().fill(Poolsuite.pal.hairline).frame(height: 1)
    }
}

// MARK: - Buttons

/// Beveled pixel button: 2pt border, 4pt radius, 2pt bottom bevel; pressed sinks 2pt.
struct PixelButtonStyle: ButtonStyle {
    var fill: Color? = nil          // nil = page background
    var pressedFill: Color? = nil

    func makeBody(configuration: Configuration) -> some View {
        let bg = configuration.isPressed ? (pressedFill ?? Poolsuite.pal.pressed) : (fill ?? Poolsuite.pal.background)
        configuration.label
            .font(Poolsuite.Fonts.pixel(13, bold: true))
            .foregroundStyle(Poolsuite.pal.ink)
            .padding(.vertical, 10)
            .padding(.horizontal, 14)
            .background(bg)
            .clipShape(RoundedRectangle(cornerRadius: Poolsuite.Layout.radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Poolsuite.Layout.radius, style: .continuous)
                    .stroke(Poolsuite.pal.ink, lineWidth: Poolsuite.Layout.border)
            )
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(Poolsuite.pal.ink)
                    .frame(height: 2)
                    .padding(.horizontal, 3)
                    .offset(y: -1.5)
            }
            .offset(y: configuration.isPressed ? 2 : 0)
            .animation(.easeOut(duration: 0.06), value: configuration.isPressed)
    }
}

/// Segmented transport cell pair, spec §6.
struct SegmentedPixelControl: View {
    enum Cell { case play, stop, prev, next }
    let left: Cell
    let right: Cell
    var active: (Cell) -> Bool
    var action: (Cell) -> Void
    var cellWidth: CGFloat = 72

    var body: some View {
        HStack(spacing: 0) {
            cellView(left)
            Rectangle().fill(Poolsuite.pal.ink).frame(width: Poolsuite.Layout.border)
            cellView(right)
        }
        .clipShape(RoundedRectangle(cornerRadius: Poolsuite.Layout.radius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Poolsuite.Layout.radius, style: .continuous)
                .stroke(Poolsuite.pal.ink, lineWidth: Poolsuite.Layout.border)
        )
    }

    @ViewBuilder
    private func cellView(_ cell: Cell) -> some View {
        let isActive = active(cell)
        Button {
            Poolsuite.interact()
            action(cell)
        } label: {
            PixelGlyph(kind: cell == .play ? .play : cell == .stop ? .stop : cell == .prev ? .prev : .next,
                       size: 20,
                       color: .black)
                .frame(width: cellWidth, height: 52)
                .background(isActive ? Poolsuite.pal.accent : Poolsuite.pal.background)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibility(for: cell))
    }

    private func accessibility(for cell: Cell) -> String {
        switch cell {
        case .play: return "Play"
        case .stop: return "Stop"
        case .prev: return "Previous track"
        case .next: return "Next track"
        }
    }
}

/// Dark LCD panel with dither overlay.
struct LCDPanel<Content: View>: View {
    @ViewBuilder var content: () -> Content
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Poolsuite.Layout.radius, style: .continuous)
                .fill(Poolsuite.pal.panel)
            RoundedRectangle(cornerRadius: Poolsuite.Layout.radius, style: .continuous)
                .stroke(Poolsuite.pal.panelEdge, lineWidth: 2)
            DitherOverlay(opacity: 0.10)
                .clipShape(RoundedRectangle(cornerRadius: Poolsuite.Layout.radius, style: .continuous))
            content()
        }
    }
}

/// Glowing green LED, or dim when off.
struct LedIndicator: View {
    var on: Bool
    var body: some View {
        ZStack {
            if on {
                Circle().fill(PoolsuitePalette.led.opacity(0.55)).frame(width: 18, height: 18).blur(radius: 5)
            }
            Circle()
                .fill(on ? PoolsuitePalette.led : PoolsuitePalette.ledDim)
                .frame(width: 9, height: 9)
                .overlay(Circle().stroke(Color.black.opacity(0.6), lineWidth: 1))
        }
        .frame(width: 18, height: 18)
        .accessibilityLabel(on ? "On air" : "Off air")
    }
}

/// Palm-frond glyph (original artwork).
struct PalmGlyph: View {
    var color: SwiftUI.Color = Poolsuite.pal.ink
    var body: some View {
        Canvas { context, size in
            let w = size.width, h = size.height
            var trunk = Path()
            trunk.move(to: CGPoint(x: w * 0.46, y: h))
            trunk.addQuadCurve(to: CGPoint(x: w * 0.54, y: h * 0.42), control: CGPoint(x: w * 0.42, y: h * 0.72))
            context.stroke(trunk, with: .color(color), style: StrokeStyle(lineWidth: w * 0.075, lineCap: .round))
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
            for dx in [-0.09, 0.02, 0.12] {
                let rect = CGRect(x: w * (0.5 + dx) - w * 0.035, y: h * 0.42, width: w * 0.07, height: w * 0.07)
                context.fill(Path(ellipseIn: rect), with: .color(color))
            }
        }
    }
}

// MARK: - Layout helpers

/// Centers tab content in a column capped at `Layout.contentMaxWidth` so
/// panels/buttons never stretch edge-to-edge on wide screens.
struct ContentColumn: ViewModifier {
    func body(content: Content) -> some View {
        content
            .frame(maxWidth: Poolsuite.Layout.contentMaxWidth, alignment: .center)
            .frame(maxWidth: .infinity, alignment: .center)
    }
}

extension View {
    func contentColumn() -> some View { modifier(ContentColumn()) }
}
