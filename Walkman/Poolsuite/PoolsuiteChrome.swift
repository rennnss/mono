import SwiftUI

// MARK: - Wordmark (condensed serif + teal script tail)
struct PoolsuiteLogo: View {
    var size: CGFloat = 20
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Text("POOLSUITE")
                .font(.custom("Georgia-Bold", size: size).width(.condensed))
                .tracking(1)
                .foregroundStyle(Poolsuite.pal.ink)
            Text("fm")
                .font(Poolsuite.Fonts.script(size * 0.78))
                .foregroundStyle(Poolsuite.pal.logoTeal)
                .rotationEffect(.degrees(-8))
                .offset(x: size * 0.28, y: size * 0.32)
        }
        .accessibilityLabel("Poolsuite FM")
    }
}

// MARK: - Top bar (spec §4.1)
struct PoolsuiteTopBar: View {
    enum Center {
        case logo
        case title(String)
    }
    let center: Center
    let onSettings: () -> Void
    let onTheme: () -> Void
    let onRemote: () -> Void
    var showLed: Bool = false
    var ledOn: Bool = false

    var body: some View {
        ZStack {
            switch center {
            case .logo:
                HStack(spacing: 10) {
                    PoolsuiteLogo(size: 19)
                    if showLed {
                        HStack(spacing: 4) {
                            PixelGlyph(kind: .radio, size: 15, color: .white)
                                .frame(width: 24, height: 24)
                                .background(Poolsuite.pal.panel)
                                .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                            LedIndicator(on: ledOn)
                        }
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(Poolsuite.pal.panel)
                        .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 5, style: .continuous).stroke(Poolsuite.pal.ink, lineWidth: 2))
                    }
                }
            case .title(let text):
                Text(text)
                    .font(Poolsuite.Fonts.display(22))
                    .foregroundStyle(Poolsuite.pal.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            HStack(spacing: 6) {
                iconButton(glyph: .gear, label: "Settings", action: onSettings)
                iconButton(glyph: .brush, label: "Theme", action: onTheme)
                Spacer()
            }
            HStack {
                Spacer()
                iconButton(glyph: .speaker, label: "Audio output", action: onRemote)
            }
        }
        .frame(height: 52)
        .padding(.horizontal, Poolsuite.Layout.margin)
        .background(Poolsuite.pal.background)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Poolsuite.pal.ink).frame(height: 2)
        }
    }

    private func iconButton(glyph: PixelGlyphKind, label: String, action: @escaping () -> Void) -> some View {
        Button {
            Poolsuite.interact()
            action()
        } label: {
            PixelGlyph(kind: glyph, size: 21, color: Poolsuite.pal.ink)
                .frame(width: 42, height: 42)
                .background(Poolsuite.pal.background)
                .clipShape(RoundedRectangle(cornerRadius: Poolsuite.Layout.radius, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: Poolsuite.Layout.radius, style: .continuous)
                    .stroke(Poolsuite.pal.ink, lineWidth: 2))
                .overlay(alignment: .bottom) { Rectangle().fill(Poolsuite.pal.ink).frame(height: 2).padding(.horizontal, 4).offset(y: -1.5) }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

// MARK: - Tab bar (spec §4.2, three folder tabs, shared baseline)
enum PoolsuiteTab: Int, CaseIterable {
    case player, mixtapes, newsroom

    var title: String {
        switch self {
        case .player: return "PLAYER"
        case .mixtapes: return "MIXTAPES"
        case .newsroom: return "NEWSROOM"
        }
    }
    var glyph: PixelGlyphKind {
        switch self {
        case .player: return .martini
        case .mixtapes: return .disc
        case .newsroom: return .envelope
        }
    }
}

struct PoolsuiteTabBar: View {
    @Binding var selection: PoolsuiteTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(PoolsuiteTab.allCases, id: \.self) { tab in
                let isActive = tab == selection
                Button {
                    Poolsuite.interact()
                    withAnimation(.easeInOut(duration: 0.12)) { selection = tab }
                } label: {
                    VStack(spacing: 3) {
                        PixelGlyph(kind: tab.glyph, size: 22,
                                   color: isActive ? Poolsuite.pal.ink : Poolsuite.pal.ink.opacity(0.55))
                            .frame(height: 24)
                        Text(tab.title)
                            .font(Poolsuite.Fonts.pixel(10, bold: isActive))
                            .foregroundStyle(isActive ? Poolsuite.pal.ink : Poolsuite.pal.ink.opacity(0.55))
                    }
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .padding(.vertical, 6)
                    .background(isActive ? Poolsuite.pal.pressed : Color.clear)
                    .overlay(alignment: .top) {
                        Rectangle()
                            .fill(isActive ? Poolsuite.pal.ink : Color.clear)
                            .frame(height: 2)
                    }
                    .offset(y: isActive ? 2 : 0)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(isActive ? [.isSelected] : [])
            }
        }
        .background(
            Poolsuite.pal.background
                .overlay(Rectangle().fill(Poolsuite.pal.ink).frame(height: 2), alignment: .top)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}

// MARK: - Speaker grille with DYNAMIC STEREO text
struct SpeakerGrille: View {
    /// nil = fill available width (used by the transport bar)
    var width: CGFloat? = nil
    var body: some View {
        ZStack {
            Canvas { context, size in
                guard size.width > 24 else { return }
                let r = CGRect(x: 4, y: 0, width: size.width - 8, height: size.height)
                let step: CGFloat = 6
                var x = r.minX + 3
                while x < r.maxX {
                    var y: CGFloat = 8
                    while y < size.height - 6 {
                        let inHole = abs(x - size.width / 2) < 34 && abs(y - size.height / 2) < 8
                        if !inHole {
                            context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 3.4, height: 3.4)),
                                         with: .color(Poolsuite.pal.ink))
                        }
                        y += step
                    }
                    x += step
                }
            }
            Text("DYNAMIC\nSTEREO")
                .font(Poolsuite.Fonts.pixel(8, bold: true))
                .foregroundStyle(Poolsuite.pal.ink)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 4)
                .padding(.vertical, 2)
                .background(Poolsuite.pal.background)
        }
        .frame(width: width, height: 46)
        .frame(maxWidth: width == nil ? .infinity : nil)
        .accessibilityHidden(true)
    }
}

// MARK: - Transport buttons + row (reference style)

/// Big rounded transport buttons: teal play, cream stop/skip.
private struct TransportButton: View {
    let kind: PixelGlyphKind
    var fill: Color
    var action: () -> Void
    var accessibility: String

    var body: some View {
        Button(action: {
            Poolsuite.interact()
            action()
        }) {
            PixelGlyph(kind: kind, size: 21, color: Color(hex: "141414"))
                .frame(width: 62, height: 52)
                .background(fill)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(Color(hex: "141414"), lineWidth: 2))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibility)
    }
}

/// Layout: [teal play/pause] [cream stop]   DYNAMIC STEREO grille   [prev] [next]
struct TransportBar: View {
    let isPlaying: Bool
    let onPlay: () -> Void   // toggle play/pause
    let onStop: () -> Void
    let onPrev: () -> Void
    let onNext: () -> Void

    private let cream = Color(hex: "F5F0E6")
    private let teal = Color(hex: "6FCBD0")

    var body: some View {
        HStack(spacing: 10) {
            TransportButton(kind: isPlaying ? .stop : .play, fill: teal, action: onPlay,
                            accessibility: isPlaying ? "Pause" : "Play")
            TransportButton(kind: .stop, fill: cream, action: onStop, accessibility: "Stop")
            SpeakerGrille()
            TransportButton(kind: .prev, fill: cream, action: onPrev, accessibility: "Previous track")
            TransportButton(kind: .next, fill: cream, action: onNext, accessibility: "Next track")
        }
        .frame(height: 56)
    }
}

// MARK: - Seek bar (progress on the bar itself)

/// Playback progress bar: filled track, knob, and the elapsed/total time
/// rendered on top of the bar itself. Drag or tap to seek.
struct PoolsuiteSeekBar: View {
    let progress: Double           // 0...1
    let elapsed: String
    let remaining: String
    var isLive: Bool = false       // live radio: no seeking, shows LIVE
    var onSeek: ((Double) -> Void)? = nil

    @State private var dragProgress: Double? = nil

    private var shownProgress: Double {
        min(1, max(0, dragProgress ?? progress))
    }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let knob: CGFloat = 16
            let trackH: CGFloat = 10
            let fillW = max(0, w * CGFloat(shownProgress))
            ZStack(alignment: .leading) {
                // Track
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(Poolsuite.pal.ink.opacity(0.16))
                    .frame(height: trackH)
                // Fill
                if fillW > 0 {
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(Poolsuite.pal.accent)
                        .frame(width: fillW, height: trackH)
                }
                // Time caption ON the bar
                Text(isLive ? "LIVE" : "\(elapsed) / -\(remaining)")
                    .font(Poolsuite.Fonts.pixel(9, bold: true))
                    .foregroundStyle(Poolsuite.pal.ink)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(Poolsuite.pal.background.opacity(0.85))
                    .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
                    .frame(maxWidth: .infinity, alignment: .center)
                // Knob
                if !isLive {
                    Circle()
                        .fill(Poolsuite.pal.background)
                        .overlay(Circle().stroke(Poolsuite.pal.ink, lineWidth: 2))
                        .frame(width: knob, height: knob)
                        .offset(x: min(max(0, fillW - knob / 2), w - knob))
                }
            }
            .frame(height: 30)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0, coordinateSpace: .local)
                    .onChanged { value in
                        guard !isLive else { return }
                        dragProgress = min(1, max(0, Double(value.location.x / w)))
                    }
                    .onEnded { value in
                        guard !isLive else { return }
                        let target = min(1, max(0, Double(value.location.x / w)))
                        dragProgress = nil
                        onSeek?(target)
                    }
            )
        }
        .frame(height: 30)
        .accessibilityElement()
        .accessibilityLabel(isLive ? "Live broadcast" : "Seek")
        .accessibilityValue(isLive ? "On air" : "\(elapsed) elapsed, \(remaining) remaining")
        .accessibilityAdjustableAction { direction in
            guard !isLive else { return }
            let delta: Double = direction == .increment ? 0.05 : -0.05
            onSeek?(min(1, max(0, shownProgress + delta)))
        }
    }
}
