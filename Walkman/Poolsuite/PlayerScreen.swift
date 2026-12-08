import SwiftUI

/// Player screen: top bar + TV panel + channel dropdown +
/// vinyl artwork scrubber + track box + seek bar + transport.
/// LIVE stream or local library.
struct PlayerScreen: View {
    @EnvironmentObject var viewModel: WalkmanViewModel
    @ObservedObject private var radio = RadioService.shared

    enum Channel: String, CaseIterable {
        case live = "Poolsuite: ON AIR"
        case library = "Local Library"
        var label: String { rawValue }
    }
    @AppStorage("poolsuite.defaultChannel") private var defaultChannel: String = "live"
    @State private var channel: Channel = .live
    @State private var dropdownOpen = false
    @State private var liked = false
    @State private var showSettings = false
    @State private var showTheme = false
    @State private var showRemote = false

    var body: some View {
        ZStack {
            PaperBackground()
            VStack(spacing: 0) {
                PoolsuiteTopBar(
                    center: .logo,
                    onSettings: { showSettings = true },
                    onTheme: { showTheme = true },
                    onRemote: { showRemote = true },
                    showLed: true,
                    ledOn: isPlaying
                )
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        tvPanel
                        channelDropdown
                        vinylSection
                        trackInfoRow
                        PoolsuiteSeekBar(
                            progress: isLive ? 1 : viewModel.progress,
                            elapsed: isLive ? "LIVE" : viewModel.currentTimeString,
                            remaining: isLive ? "ON AIR" : viewModel.remainingTimeString,
                            isLive: isLive,
                            onSeek: { frac in viewModel.seek(to: frac) }
                        )
                        TransportBar(
                            isPlaying: isPlaying,
                            onPlay: { togglePlayback() },
                            onStop: { stopPlayback() },
                            onPrev: { if channel == .library { viewModel.playPrevious() } },
                            onNext: { if channel == .library { viewModel.playNext() } }
                        )
                        .padding(.top, 2)
                    }
                    .padding(.horizontal, Poolsuite.Layout.margin)
                    .padding(.top, 10)
                    .padding(.bottom, 20)
                    .contentColumn()
                }
                LinearGradient(colors: [Poolsuite.pal.background.opacity(0), Poolsuite.pal.background],
                               startPoint: .top, endPoint: .bottom)
                    .frame(height: 18)
                    .padding(.bottom, -18)
                    .allowsHitTesting(false)
            }
        }
        .sheet(isPresented: $showSettings) { SettingsSheet() }
        .sheet(isPresented: $showTheme) { ThemeSheet() }
        .sheet(isPresented: $showRemote) { RemoteSheet() }
        .onAppear {
            channel = defaultChannel == "library" ? .library : .live
        }
        .onChange(of: defaultChannel) { _, newValue in
            channel = newValue == "library" ? .library : .live
        }
        .onDisappear {
            // Keep audio route tidy when leaving the player tab.
            if channel == .live { radio.stop() }
        }
    }

    // MARK: TV panel (spec §6, item 2)

    private var tvPanel: some View {
        VStack(spacing: 6) {
            Text("HIGH QUALITY ULTRA SUMMER SOUND")
                .font(.custom("Georgia-BoldItalic", size: 15))
                .foregroundStyle(Color(hex: "F5F0E6"))
                .shadow(color: .black, radius: 0, x: 0.6, y: 1.2)
                .tracking(0.5)
                .lineLimit(1)
                .minimumScaleFactor(0.62)
                .padding(.top, 10)

            HStack(spacing: 8) {
                Text("DIGITAL")
                    .font(Poolsuite.Fonts.pixel(9, bold: true))
                    .foregroundStyle(Color(hex: "F5F0E6"))
                    .padding(.horizontal, 8).padding(.vertical, 2)
                    .overlay(Capsule().stroke(Color(hex: "F5F0E6"), lineWidth: 1.4))
                Text("BASS")
                    .font(Poolsuite.Fonts.pixel(10, bold: true))
                    .foregroundStyle(.black)
                    .padding(.horizontal, 10).padding(.vertical, 2)
                    .background(Color(hex: "D8D4CC"))
                    .clipShape(RoundedRectangle(cornerRadius: 2, style: .continuous))
                Text("PFM Pro")
                    .font(.custom("Georgia", size: 13))
                    .italic()
                    .foregroundStyle(Color(hex: "D8D4CC"))
            }

            // screen
            ZStack(alignment: .topLeading) {
                DitheredSunsetView()
                PoolTVLogo()
                    .padding(10)
            }
            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).stroke(Poolsuite.pal.panelEdge, lineWidth: 2))
            .frame(height: 265)
            .padding(.horizontal, 10)

            // footer strip
            HStack {
                Rectangle().fill(Color(hex: "3A3A3A")).frame(height: 1)
                Text("ELECTRONIC SHOCK PROTECTION")
                    .font(Poolsuite.Fonts.pixel(7))
                    .foregroundStyle(Color(hex: "9A9A9A"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Spacer(minLength: 8)
                Text("POOLSUITE SOUND")
                    .font(Poolsuite.Fonts.pixel(8, bold: true))
                    .foregroundStyle(Color(hex: "0B0B0B"))
                    .background(Color(hex: "D8D4CC"))
                    .overlay(Rectangle().stroke(Color(hex: "9A9A9A"), lineWidth: 1.2))
                    .padding(.horizontal, 6).padding(.vertical, 2)
                Spacer(minLength: 8)
                Rectangle().fill(Color(hex: "3A3A3A")).frame(height: 1)
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 10)
        }
        .background(Poolsuite.pal.panel)
        .clipShape(RoundedRectangle(cornerRadius: Poolsuite.Layout.panelRadius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Poolsuite.Layout.panelRadius, style: .continuous).stroke(Poolsuite.pal.panelEdge, lineWidth: 2))
        .overlay(DitherOverlay(opacity: 0.10).clipShape(RoundedRectangle(cornerRadius: Poolsuite.Layout.panelRadius, style: .continuous)))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Poolsuite TV, Ultra Summer Sound")
    }

    // MARK: Channel dropdown (spec §6 item 3)

    private var channelDropdown: some View {
        ZStack(alignment: .top) {
            Button {
                Poolsuite.interact()
                withAnimation(.easeInOut(duration: 0.18)) { dropdownOpen.toggle() }
            } label: {
                HStack {
                    Text("Channel: \(channel.label)")
                        .font(Poolsuite.Fonts.pixel(13, bold: true))
                        .foregroundStyle(Poolsuite.pal.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Spacer()
                    Triangle()
                        .fill(Poolsuite.pal.ink)
                        .frame(width: 14, height: 9)
                        .rotationEffect(.degrees(dropdownOpen ? 180 : 0))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 13)
                .background(Poolsuite.pal.background)
                .clipShape(RoundedRectangle(cornerRadius: Poolsuite.Layout.radius, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: Poolsuite.Layout.radius, style: .continuous).stroke(Poolsuite.pal.ink, lineWidth: 2))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Channel, currently \(channel.label)")

            if dropdownOpen {
                VStack(spacing: 0) {
                    ForEach(Channel.allCases, id: \.self) { option in
                        Button {
                            Poolsuite.interact()
                            if channel == .live, option == .library { radio.stop() }
                            channel = option
                            dropdownOpen = false
                        } label: {
                            HStack {
                                Text(option.label)
                                    .font(Poolsuite.Fonts.pixel(13, bold: option == channel))
                                    .foregroundStyle(Poolsuite.pal.ink)
                                Spacer()
                                if option == channel {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 12, weight: .heavy))
                                        .foregroundStyle(Poolsuite.pal.ink)
                                }
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 12)
                            .background(option == channel ? Poolsuite.pal.pressed : Poolsuite.pal.background)
                        }
                        .buttonStyle(.plain)
                        if option != Channel.allCases.last { Hairline() }
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: Poolsuite.Layout.radius, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: Poolsuite.Layout.radius, style: .continuous).stroke(Poolsuite.pal.ink, lineWidth: 2))
                .offset(y: 52)
                .zIndex(10)
                .shadow(color: .black.opacity(0.28), radius: 0, x: 0, y: 5)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .zIndex(10)
    }

    // MARK: Vinyl (full-disc artwork, drag to scrub)

    private var vinylSection: some View {
        VinylDeck(
            isPlaying: isPlaying,
            diameter: 205,
            labelText: vinylLabel,
            artwork: currentArtwork,
            onSeekBy: channel == .library ? { viewModel.seekBy($0) } : nil
        )
        .frame(maxWidth: .infinity)
        .frame(height: 232)
        .overlay(alignment: .bottom) {
            if channel == .library {
                Text("DRAG THE VINYL TO SCRUB")
                    .font(Poolsuite.Fonts.pixel(8))
                    .foregroundStyle(Poolsuite.pal.inkMuted)
                    .tracking(1)
            }
        }
    }

    // MARK: Track box + heart/share (spec §6, item 4)

    private var trackInfoRow: some View {
        HStack(alignment: .top, spacing: 7) {
            if let art = currentArtwork {
                Image(uiImage: art)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 64, height: 64)
                    .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).stroke(Poolsuite.pal.ink, lineWidth: 2))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(trackTitle)
                    .font(Poolsuite.Fonts.pixel(18, bold: true))
                    .foregroundStyle(Poolsuite.pal.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Text(trackSubtitle)
                    .font(Poolsuite.Fonts.pixel(12))
                    .foregroundStyle(Poolsuite.pal.inkMuted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                HStack(spacing: 6) {
                    Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(Poolsuite.pal.ink)
                    Text(statusLine)
                        .font(Poolsuite.Fonts.pixel(10))
                        .foregroundStyle(Poolsuite.pal.inkMuted)
                        .lineLimit(1)
                    if isLive {
                        BlinkingBlock()
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 92, alignment: .leading)
            .background(Poolsuite.pal.background)
            .clipShape(RoundedRectangle(cornerRadius: Poolsuite.Layout.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Poolsuite.Layout.radius, style: .continuous).stroke(Poolsuite.pal.ink, lineWidth: 2))

            VStack(spacing: 7) {
                Button {
                    Poolsuite.interact()
                    liked.toggle()
                } label: {
                    PixelGlyph(kind: .heart, size: 20, color: Poolsuite.pal.ink)
                        .frame(width: 68, height: 44)
                        .background(liked ? Poolsuite.pal.pressed : Poolsuite.pal.background)
                        .clipShape(RoundedRectangle(cornerRadius: Poolsuite.Layout.radius, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: Poolsuite.Layout.radius, style: .continuous).stroke(Poolsuite.pal.ink, lineWidth: 2))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(liked ? "Unlike" : "Like")
                .accessibilityAddTraits(liked ? [.isSelected] : [])

                ShareLink(item: shareText) {
                    PixelGlyph(kind: .share, size: 20, color: Poolsuite.pal.ink)
                        .frame(width: 68, height: 44)
                        .background(Poolsuite.pal.background)
                        .clipShape(RoundedRectangle(cornerRadius: Poolsuite.Layout.radius, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: Poolsuite.Layout.radius, style: .continuous).stroke(Poolsuite.pal.ink, lineWidth: 2))
                }
                .simultaneousGesture(TapGesture().onEnded { Poolsuite.interact() })
                .accessibilityLabel("Share")
            }
        }
    }

    // MARK: State helpers

    private var isLive: Bool { channel == .live }
    private var isPlaying: Bool { isLive ? radio.isPlaying : viewModel.isPlaying }

    private var currentArtwork: UIImage? {
        guard !isLive else { return nil }
        if let a = viewModel.currentArtwork { return a }
        return viewModel.allSongs.first(where: { $0.title == viewModel.currentTrack })?.artwork
    }

    private var trackTitle: String {
        if isLive {
            if radio.isPlaying {
                return radio.nowPlayingText.isEmpty ? "Poolsuite: ON AIR" : radio.nowPlayingText
            }
            return "Tuning in.."
        }
        let t = viewModel.currentTrack
        return (t == "No Tape" || t.isEmpty) ? "No tape loaded" : t
    }

    private var trackSubtitle: String {
        if isLive {
            return radio.isPlaying ? "POOLSUITE FM · LIVE" : "Please hold"
        }
        return viewModel.currentArtist == "Unknown Artist" ? "Local library" : viewModel.currentArtist
    }

    private var statusLine: String {
        if isLive {
            return radio.isBuffering ? "BUFFERING…" : (radio.isPlaying ? "ON AIR" : "OFF AIR")
        }
        return viewModel.currentTimeString
    }

    private var vinylLabel: String {
        if isLive { return "POOLSUITE" }
        let t = viewModel.currentTrack
        return (t == "No Tape" || t.isEmpty) ? "MONO" : "SIDE A"
    }

    private var shareText: String {
        isLive
            ? "Listening to Poolsuite FM — poolsuite.net"
            : "Listening to \(trackTitle) on mono"
    }

    private func togglePlayback() {
        if isLive { radio.toggle() } else { viewModel.togglePlayPause() }
    }

    private func stopPlayback() {
        if isLive {
            radio.stop()
        } else {
            AudioManager.shared.stop()
        }
    }
}

/// Simple down-pointing triangle for the dropdown.
private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}


/// Blinking VHS-style block cursor for the LIVE status line.
private struct BlinkingBlock: View {
    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.53)) { timeline in
            let tick = Int(timeline.date.timeIntervalSinceReferenceDate / 0.53)
            Text("▮")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(Poolsuite.pal.ink)
                .opacity(tick % 2 == 0 ? 1 : 0.15)
        }
        .accessibilityHidden(true)
    }
}
