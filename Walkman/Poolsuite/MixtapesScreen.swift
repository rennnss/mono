import SwiftUI

/// Mixtapes screen: the "tape" experience for the local library —
/// big picture-disc, waveform, LCD readout panels and transport —
/// with the importable track list below.
struct MixtapesScreen: View {
    @EnvironmentObject var viewModel: WalkmanViewModel
    @State private var showSettings = false
    @State private var showTheme = false
    @State private var showRemote = false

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
                    VStack(spacing: 12) {
                        vinylSection
                        WaveformStrip(progress: viewModel.progress, seed: 11, height: 48)
                        lcdPanels
                        TransportBar(
                            isPlaying: viewModel.isPlaying,
                            onPlay: { viewModel.togglePlayPause() },
                            onStop: { AudioManager.shared.stop() },
                            onPrev: { viewModel.playPrevious() },
                            onNext: { viewModel.playNext() }
                        )
                        libraryHeader
                        importHint
                        trackList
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
        .sheet(isPresented: $viewModel.showDocumentPicker) {
            DocumentPicker(isPresented: $viewModel.showDocumentPicker) { urls in
                viewModel.importURLs(urls)
            }
        }
    }

    // MARK: Vinyl hero (full-disc artwork, drag to scrub)

    private var vinylSection: some View {
        GeometryReader { geo in
            let d = min(geo.size.width * 0.78, 300)
            VinylDeck(
                isPlaying: viewModel.isPlaying,
                diameter: d,
                labelText: "SIDE A",
                artwork: currentArtwork,
                onSeekBy: { viewModel.seekBy($0) }
            )
            .frame(maxWidth: .infinity, minHeight: d * 1.04)
        }
        .frame(height: 320)
    }

    // MARK: LCD panels (left: meta, right: description)

    private var lcdPanels: some View {
        HStack(spacing: 10) {
            LCDPanel {
                VStack(alignment: .leading, spacing: 3) {
                    Text(currentTitle)
                        .font(Poolsuite.Fonts.pixel(13, bold: true))
                        .foregroundStyle(Poolsuite.pal.panelText)
                        .lineLimit(1).minimumScaleFactor(0.6)
                    Text(currentArtist)
                        .font(Poolsuite.Fonts.pixel(9))
                        .foregroundStyle(Poolsuite.pal.accent)
                        .lineLimit(1)
                    Rectangle().fill(Color(hex: "3A3A3A")).frame(height: 1).padding(.vertical, 2)
                    Text("DURATION  \(viewModel.durationClock)")
                        .font(Poolsuite.Fonts.pixel(8))
                        .foregroundStyle(Poolsuite.pal.panelText.opacity(0.75))
                    Text(viewModel.currentTrackPosition.isEmpty ? "TAPE DECK" : viewModel.currentTrackPosition)
                        .font(Poolsuite.Fonts.pixel(8))
                        .foregroundStyle(Poolsuite.pal.panelText.opacity(0.55))
                }
                .padding(10)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            }
            .frame(height: 96)

            LCDPanel {
                VStack(alignment: .leading, spacing: 4) {
                    Text("THE MIX")
                        .font(Poolsuite.Fonts.pixel(9, bold: true))
                        .foregroundStyle(Poolsuite.pal.accent)
                    Text(mixBlurb)
                        .font(.system(size: 10))
                        .foregroundStyle(Poolsuite.pal.panelText.opacity(0.92))
                        .lineLimit(4)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(10)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            }
            .frame(height: 96)
        }
    }

    private var mixBlurb: String {
        if viewModel.allSongs.isEmpty {
            return "Nothing on deck yet. Import files below and they will be waiting here next launch."
        }
        return "Local wax, served straight from this iPhone. Drag the vinyl to scrub, tap a track below to flip sides."
    }

    // MARK: Library list

    private var libraryHeader: some View {
        HStack(spacing: 10) {
            Text("IMPORTED TRACKS (\(viewModel.allSongs.count))")
                .font(Poolsuite.Fonts.pixel(12, bold: true))
                .foregroundStyle(Poolsuite.pal.ink)
            Spacer()
            Button {
                Poolsuite.interact()
                viewModel.showDocumentPicker = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "square.and.arrow.down")
                        .font(.system(size: 12, weight: .bold))
                    Text("IMPORT")
                        .font(Poolsuite.Fonts.pixel(11, bold: true))
                }
                .foregroundStyle(Poolsuite.pal.ink)
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(Poolsuite.pal.background)
                .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).stroke(Poolsuite.pal.ink, lineWidth: 2))
                .overlay(alignment: .bottom) {
                    Rectangle().fill(Poolsuite.pal.ink).frame(height: 2).padding(.horizontal, 4).offset(y: -1.5)
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Import audio files")
        }
        .padding(.top, 2)
    }

    private var importHint: some View {
        Text("Files are copied into the app; they persist between launches.")
            .font(.system(size: 11))
            .foregroundStyle(Poolsuite.pal.inkMuted)
    }

    @ViewBuilder
    private var trackList: some View {
        if viewModel.allSongs.isEmpty {
            emptyState
        } else {
            VStack(spacing: 0) {
                ForEach(Array(viewModel.allSongs.enumerated()), id: \.element.id) { index, song in
                    trackRow(index: index, song: song)
                    if index < viewModel.allSongs.count - 1 { Hairline() }
                }
            }
            .background(Poolsuite.pal.background)
            .overlay(RoundedRectangle(cornerRadius: Poolsuite.Layout.radius, style: .continuous).stroke(Poolsuite.pal.ink, lineWidth: 2))
            .clipShape(RoundedRectangle(cornerRadius: Poolsuite.Layout.radius, style: .continuous))
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            PixelGlyph(kind: .disc, size: 52, color: Poolsuite.pal.inkMuted)
            Text("NO TAPES YET")
                .font(Poolsuite.Fonts.pixel(14, bold: true))
                .foregroundStyle(Poolsuite.pal.ink)
            Text("Tap IMPORT and pick audio files or a folder.\nThey'll stay here — no need to re-import next time.")
                .font(.system(size: 12))
                .multilineTextAlignment(.center)
                .foregroundStyle(Poolsuite.pal.inkMuted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
        .overlay(RoundedRectangle(cornerRadius: Poolsuite.Layout.radius, style: .continuous)
            .stroke(Poolsuite.pal.hairline, style: StrokeStyle(lineWidth: 2, dash: [6, 4])))
    }

    private func trackRow(index: Int, song: MusicItem) -> some View {
        let isCurrent = song.title == viewModel.currentTrack
        return HStack(spacing: 10) {
            Button {
                Poolsuite.interact()
                viewModel.playTrack(song)
            } label: {
                HStack(spacing: 10) {
                    artwork(for: song, size: 48)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(song.title)
                            .font(Poolsuite.Fonts.pixel(12, bold: isCurrent))
                            .foregroundStyle(Poolsuite.pal.ink)
                            .lineLimit(1)
                        Text(song.artist)
                            .font(Poolsuite.Fonts.pixel(9))
                            .foregroundStyle(Poolsuite.pal.inkMuted)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 4)
                    if isCurrent && viewModel.isPlaying {
                        EqualizerBars()
                    } else {
                        Image(systemName: "play.fill")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(Poolsuite.pal.inkMuted)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Play \(song.title)")

            Button {
                Poolsuite.interact()
                viewModel.deleteImportedTrack(song)
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Poolsuite.pal.inkMuted)
                    .frame(width: 34, height: 34)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Remove \(song.title) from library")
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(isCurrent ? Poolsuite.pal.pressed : Color.clear)
    }

    @ViewBuilder
    private func artwork(for song: MusicItem, size: CGFloat) -> some View {
        if let art = song.artwork {
            Image(uiImage: art)
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).stroke(Poolsuite.pal.ink, lineWidth: 1.5))
        } else {
            ZStack {
                Rectangle()
                    .fill(Poolsuite.pal.pressed)
                    .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                PixelGlyph(kind: .disc, size: 20, color: Poolsuite.pal.inkMuted)
            }
            .frame(width: size, height: size)
            .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).stroke(Poolsuite.pal.ink, lineWidth: 1.5))
        }
    }

    private var currentArtwork: UIImage? {
        if let a = viewModel.currentArtwork { return a }
        return viewModel.allSongs.first(where: { $0.title == viewModel.currentTrack })?.artwork
    }

    private var currentTitle: String {
        let t = viewModel.currentTrack
        return (t == "No Tape" || t.isEmpty) ? "NO TAPE" : t.uppercased()
    }

    private var currentArtist: String {
        let a = viewModel.currentArtist
        return (a == "Unknown Artist" || a.isEmpty) ? "LOCAL FILE" : a.uppercased()
    }
}

/// Tiny 4-bar animated equalizer for the playing row.
struct EqualizerBars: View {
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
