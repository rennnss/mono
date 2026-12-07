import SwiftUI

/// Mixtapes screen (spec §7): full-bleed vinyl hero, waveform strip,
/// two LCD panels, shared transport bar — and the local library below.
struct MixtapesScreen: View {
    @EnvironmentObject var viewModel: WalkmanViewModel
    @State private var showSettings = false
    @State private var showTheme = false
    @State private var showRemote = false
    @State private var selectedArtwork = 0   // cycles the vinyl tint

    private let artworks: [(spine: Color, label: Color, name: String)] = [
        (Color(hex: "F3C5C5"), Color(hex: "FAF4C6"), "poolsuite"),
        (Color(hex: "26292B"), Color(hex: "E4572E"), "nite heat"),
        (Color(hex: "BDEAE3"), Color(hex: "FAF4C6"), "indie summer"),
        (Color(hex: "A0E0D7"), Color(hex: "F7D5D5"), "palm court")
    ]

    var body: some View {
        ZStack {
            PaperBackground()
            VStack(spacing: 0) {
                PoolsuiteTopBar(
                    center: .title("MIXTAPES"),
                    onSettings: { showSettings = true },
                    onTheme: { showTheme = true },
                    onRemote: { showRemote = true }
                )
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 10) {
                        vinylHero
                        WaveformStrip(progress: viewModel.progress, seed: selectedArtwork * 13 + 7)
                            .padding(.horizontal, Poolsuite.Layout.margin)
                        lcdPanels
                        TransportBar(
                            isPlaying: viewModel.isPlaying,
                            onPlay: { viewModel.togglePlayPause() },
                            onStop: { AudioManager.shared.stop() },
                            onPrev: { viewModel.playPrevious() },
                            onNext: { viewModel.playNext() }
                        )
                        .padding(.horizontal, Poolsuite.Layout.margin)
                        libraryHeader
                        localTrackList
                    }
                    .padding(.top, 6)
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
        .sheet(isPresented: $viewModel.showDocumentPicker) {
            DocumentPicker(isPresented: $viewModel.showDocumentPicker) { url in
                viewModel.loadFile(url: url)
            }
        }
    }

    // MARK: Vinyl hero (spec §7.2)

    private var vinylHero: some View {
        GeometryReader { geo in
            let d = min(geo.size.width * 0.86, 330)
            ZStack {
                VinylHero(isPlaying: viewModel.isPlaying,
                          diameter: d,
                          labelText: artworks[selectedArtwork].name,
                          artwork: currentArtwork)
                    .gesture(
                        DragGesture(minimumDistance: 30)
                            .onEnded { value in
                                if value.translation.width < -30 {
                                    Poolsuite.interact()
                                    withAnimation(.snappy) { selectedArtwork = (selectedArtwork + 1) % artworks.count }
                                } else if value.translation.width > 30 {
                                    Poolsuite.interact()
                                    withAnimation(.snappy) { selectedArtwork = (selectedArtwork - 1 + artworks.count) % artworks.count }
                                }
                            }
                    )
            }
            .frame(maxWidth: .infinity, minHeight: d * 0.94)
        }
        .frame(height: 310)
    }

    // MARK: LCD panels (spec §7.4)

    private var lcdPanels: some View {
        HStack(spacing: 10) {
            // Left: title / artist / position
            LCDPanel {
                HStack(spacing: 10) {
                    if let art = currentArtwork {
                        Image(uiImage: art)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 66, height: 66)
                            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).stroke(Poolsuite.pal.panelEdge, lineWidth: 2))
                    }
                    VStack(alignment: .leading, spacing: 3) {
                    Text(currentTitle)
                        .font(Poolsuite.Fonts.pixel(14, bold: true))
                        .foregroundStyle(Poolsuite.pal.panelText)
                        .lineLimit(1).minimumScaleFactor(0.6)
                    Text(currentArtist)
                        .font(Poolsuite.Fonts.pixel(11))
                        .foregroundStyle(Poolsuite.pal.panelText.opacity(0.78))
                        .lineLimit(1).minimumScaleFactor(0.7)
                    Rectangle().fill(Color(hex: "3A3A3A")).frame(height: 1).padding(.vertical, 2)
                    Text("TRACK \(currentIndex + 1) OF \(max(viewModel.allSongs.count, 1))")
                        .font(Poolsuite.Fonts.pixel(10))
                        .foregroundStyle(Poolsuite.pal.panelText.opacity(0.88))
                    Text(viewModel.currentTimeString)
                        .font(Poolsuite.Fonts.pixel(10))
                        .foregroundStyle(Poolsuite.pal.panelText.opacity(0.6))
                    }
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: .infinity, minHeight: 96)

            // Right: description
            LCDPanel {
                VStack(alignment: .leading, spacing: 3) {
                    Text("SIDE A")
                        .font(Poolsuite.Fonts.pixel(10, bold: true))
                        .foregroundStyle(Poolsuite.pal.accent)
                    Text(sideBlurb)
                        .font(Poolsuite.Fonts.pixel(10))
                        .foregroundStyle(Poolsuite.pal.panelText)
                        .lineLimit(3)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: .infinity, minHeight: 96)
        }
        .padding(.horizontal, Poolsuite.Layout.margin)
    }

    private var sideBlurb: String {
        if viewModel.allSongs.isEmpty {
            return "NO TAPES YET. IMPORT SOME WAX FROM FILES."
        }
        return "Imported from your library. Tap any groove to play it."
    }

    private var currentArtwork: UIImage? {
        viewModel.allSongs.first(where: { $0.title == viewModel.currentTrack })?.artwork
    }

    private var currentTitle: String {
        let t = viewModel.currentTrack
        return (t == "No Tape" || t.isEmpty) ? "NO TAPE" : t.uppercased()
    }

    private var currentArtist: String {
        let a = viewModel.currentArtist
        return (a == "Unknown Artist" || a.isEmpty) ? "LOCAL FILE" : a.uppercased()
    }

    private var currentIndex: Int {
        viewModel.allSongs.firstIndex(where: { $0.title == viewModel.currentTrack }) ?? 0
    }

    // MARK: Local library list

    private var libraryHeader: some View {
        HStack {
            Text("IMPORTED TRACKS (\(viewModel.allSongs.count))")
                .font(Poolsuite.Fonts.pixel(12, bold: true))
                .foregroundStyle(Poolsuite.pal.ink)
            Spacer()
            Button {
                Poolsuite.interact()
                viewModel.showDocumentPicker = true
            } label: {
                HStack(spacing: 6) {
                    PixelGlyph(kind: .share, size: 12, color: Poolsuite.pal.ink)
                        .rotationEffect(.degrees(180))
                    Text("IMPORT")
                        .font(Poolsuite.Fonts.pixel(11, bold: true))
                }
                .foregroundStyle(Poolsuite.pal.ink)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).stroke(Poolsuite.pal.ink, lineWidth: 2))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Import audio files")
        }
        .padding(.horizontal, Poolsuite.Layout.margin)
        .padding(.top, 4)
    }

    @ViewBuilder
    private var localTrackList: some View {
        if viewModel.allSongs.isEmpty {
            emptyState
        } else {
            VStack(spacing: 0) {
                ForEach(Array(viewModel.allSongs.enumerated()), id: \.element.id) { index, song in
                    trackRow(index: index, song: song)
                    if index < viewModel.allSongs.count - 1 { Hairline() }
                }
            }
            .padding(.horizontal, Poolsuite.Layout.margin)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            PixelGlyph(kind: .disc, size: 44, color: Poolsuite.pal.inkMuted)
            Text("NO TAPES YET")
                .font(Poolsuite.Fonts.pixel(14, bold: true))
                .foregroundStyle(Poolsuite.pal.ink)
            Text("Import audio from Files and press play.")
                .font(Poolsuite.Fonts.pixel(11))
                .foregroundStyle(Poolsuite.pal.inkMuted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 22)
    }

    private func trackRow(index: Int, song: MusicItem) -> some View {
        let isCurrent = song.title == viewModel.currentTrack
        return Button {
            Poolsuite.interact()
            viewModel.playTrack(song)
        } label: {
            HStack(spacing: 10) {
                if let art = song.artwork {
                    Image(uiImage: art)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 48, height: 48)
                        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).stroke(Poolsuite.pal.ink, lineWidth: 1.5))
                } else {
                    ZStack {
                        Rectangle()
                            .fill(Poolsuite.pal.pressed)
                            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                        PixelGlyph(kind: .disc, size: 20, color: Poolsuite.pal.inkMuted)
                    }
                    .frame(width: 48, height: 48)
                    .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).stroke(Poolsuite.pal.ink, lineWidth: 1.5))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(song.title)
                        .font(Poolsuite.Fonts.pixel(12, bold: isCurrent))
                        .foregroundStyle(Poolsuite.pal.ink)
                        .lineLimit(1)
                    Text(song.artist)
                        .font(Poolsuite.Fonts.pixel(9))
                        .foregroundStyle(Poolsuite.pal.inkMuted)
                        .lineLimit(1)
                }
                Spacer()
                if isCurrent && viewModel.isPlaying {
                    EqualizerBars()
                } else {
                    Image(systemName: "play.fill")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(Poolsuite.pal.inkMuted)
                }
            }
            .padding(.vertical, 9)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Play \(song.title)")
    }
}

/// Tiny 3-bar animated equalizer for the playing row.
struct EqualizerBars: View {
    @State private var phase: Double = 0
    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 12)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            HStack(alignment: .bottom, spacing: 2) {
                ForEach(0..<4, id: \.self) { i in
                    let h = 5 + 9 * (0.5 + 0.5 * sin(t * 6 + Double(i) * 1.4))
                    Capsule()
                        .fill(Poolsuite.pal.ink)
                        .frame(width: 3, height: h)
                }
            }
            .frame(height: 14)
        }
        .accessibilityHidden(true)
    }
}