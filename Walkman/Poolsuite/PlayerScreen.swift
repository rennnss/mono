import SwiftUI

/// "Poolsuite: ON AIR" style player. Two modes:
///  • LIVE   — streams the public Poolsuite FM mount via RadioService
///  • LIBRARY — plays the local Walkman queue through the existing view model
struct PlayerScreen: View {
    @EnvironmentObject var viewModel: WalkmanViewModel
    @StateObject private var radio = RadioService.shared

    enum Mode: String, CaseIterable {
        case live = "LIVE"
        case library = "LIBRARY"
    }
    @State private var mode: Mode = .live

    var body: some View {
        ZStack {
            PaperBackground()

            VStack(spacing: 0) {
                header
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        modeToggle
                        discArea
                        nowPlayingBlock
                        transportRow
                        footerNote
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 4)
                    .padding(.bottom, 28)
                }
            }
        }
        .onDisappear {
            // Keep audio route tidy when leaving the player tab.
            if mode == .live { radio.stop() }
        }
    }

    // MARK: Header — wordmark + live badge

    private var header: some View {
        HStack(alignment: .center) {
            HStack(spacing: 10) {
                PalmGlyph(color: Poolsuite.Color.ink)
                    .frame(width: 34, height: 34)
                VStack(alignment: .leading, spacing: 0) {
                    Text("POOLSUITE")
                        .font(Poolsuite.Fonts.display(21))
                        .tracking(4)
                        .foregroundStyle(Poolsuite.Color.ink)
                    Text("F M")
                        .font(Poolsuite.Fonts.mono(10))
                        .tracking(8)
                        .foregroundStyle(Poolsuite.Color.ink.opacity(0.75))
                }
            }
            Spacer()
            OnAirBadge(live: isLivePlaying)
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, 10)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Poolsuite.Color.ink).frame(height: 2.5)
        }
        .background(Poolsuite.Color.paper)
    }

    // MARK: Mode toggle

    private var modeToggle: some View {
        HStack(spacing: 0) {
            ForEach(Mode.allCases, id: \.self) { option in
                Button {
                    withAnimation(.snappy(duration: 0.25)) { mode = option }
                } label: {
                    Text(option.rawValue)
                        .font(Poolsuite.Fonts.mono(12))
                        .tracking(2)
                        .foregroundStyle(mode == option ? Poolsuite.Color.paper : Poolsuite.Color.ink)
                        .padding(.vertical, 9)
                        .frame(maxWidth: .infinity)
                        .background(mode == option ? Poolsuite.Color.ink : Color.clear)
                }
                .buttonStyle(.plain)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Poolsuite.Color.ink, lineWidth: 2))
        .padding(.top, 4)
    }

    // MARK: Disc

    private var discArea: some View {
        ZStack {
            // Sunburst backdrop
            Circle()
                .fill(Poolsuite.Color.cream)
                .frame(width: 250, height: 250)
                .overlay(Circle().stroke(Poolsuite.Color.ink, lineWidth: 2.5))
            CDArtworkView(isSpinning: isLivePlaying || (mode == .library && viewModel.isPlaying),
                          tint: mode == .live ? Poolsuite.Color.salmon : Poolsuite.Color.mint,
                          diameter: 208)
        }
        .padding(.top, 6)
    }

    // MARK: Now playing

    private var nowPlayingBlock: some View {
        VStack(spacing: 8) {
            Text(mode == .live ? "NOW ON AIR" : "NOW PLAYING")
                .font(Poolsuite.Fonts.mono(10))
                .tracking(2.5)
                .foregroundStyle(Poolsuite.Color.ink.opacity(0.6))

            MarqueeText(text: marqueeText,
                        font: Poolsuite.Fonts.mono(16, weight: .heavy),
                        color: Poolsuite.Color.ink)
                .frame(height: 26)
                .padding(.horizontal, 8)

            Text(subtitleText)
                .font(Poolsuite.Fonts.body(12))
                .foregroundStyle(Poolsuite.Color.ink.opacity(0.7))
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(.white.opacity(0.55))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Poolsuite.Color.ink, lineWidth: 2))
    }

    // MARK: Transport

    private var transportRow: some View {
        HStack(spacing: 18) {
            transportButton(system: "backward.fill") {
                if mode == .library { viewModel.playPrevious() }
            }
            .opacity(mode == .library ? 1 : 0.35)
            .disabled(mode == .live)

            Button {
                togglePlayback()
            } label: {
                ZStack {
                    Circle()
                        .fill(Poolsuite.Color.mint)
                        .frame(width: 76, height: 76)
                    Circle()
                        .stroke(Poolsuite.Color.ink, lineWidth: 3)
                        .frame(width: 76, height: 76)
                    Image(systemName: bigPlayIcon)
                        .font(.system(size: 30, weight: .heavy))
                        .foregroundStyle(Poolsuite.Color.ink)
                        .offset(x: isShowingPause ? 0 : 2)
                }
                .shadow(color: Poolsuite.Color.ink, radius: 0, x: 4, y: 4)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isShowingPause ? "Pause" : "Play")

            transportButton(system: "forward.fill") {
                if mode == .library { viewModel.playNext() }
            }
            .opacity(mode == .library ? 1 : 0.35)
            .disabled(mode == .live)
        }
    }

    private func transportButton(system: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: system)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Poolsuite.Color.ink)
                .frame(width: 56, height: 56)
                .background(Poolsuite.Color.cream)
                .clipShape(Circle())
                .overlay(Circle().stroke(Poolsuite.Color.ink, lineWidth: 2.5))
                .shadow(color: Poolsuite.Color.ink, radius: 0, x: 3, y: 3)
        }
        .buttonStyle(.plain)
    }

    private var footerNote: some View {
        Text(mode == .live ? "Broadcasting from the pool deck · Los Angeles" : "Playing from your local library")
            .font(Poolsuite.Fonts.mono(10))
            .foregroundStyle(Poolsuite.Color.ink.opacity(0.55))
            .multilineTextAlignment(.center)
    }

    // MARK: Derived state

    private var isLivePlaying: Bool { mode == .live && radio.isPlaying }
    private var isShowingPause: Bool { mode == .live ? radio.isPlaying : viewModel.isPlaying }
    private var bigPlayIcon: String { isShowingPause ? "pause.fill" : "play.fill" }

    private var marqueeText: String {
        if mode == .live {
            return radio.isPlaying ? radio.nowPlayingText : "POOLSUITE: ON AIR — TAP PLAY"
        }
        let track = viewModel.currentTrack.isEmpty ? "Nothing loaded" : viewModel.currentTrack
        return "\(track) — \(viewModel.currentArtist)"
    }

    private var subtitleText: String {
        if mode == .live {
            return radio.isBuffering ? "Tuning in…" : (radio.isPlaying ? "Live broadcast" : "Paused")
        }
        return "\(viewModel.currentTimeString) · local library"
    }

    private func togglePlayback() {
        switch mode {
        case .live:
            radio.toggle()
        case .library:
            viewModel.togglePlayPause()
        }
    }
}
