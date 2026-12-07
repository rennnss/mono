import SwiftUI

struct NewsroomArticle: Identifiable {
    let id = UUID()
    let date: String
    let headline: String
    let url: URL?
    let artwork: ArtworkKind

    enum ArtworkKind: CaseIterable {
        case sunset, pool, palm, disco
    }
}

// Original sample copy written for this rebuild; links out to poolsuite.net.
private let sampleArticles: [NewsroomArticle] = [
    NewsroomArticle(date: "DEC 07", headline: "Poolsuite FM Is Broadcasting Live All Summer", url: URL(string: "https://poolsuite.net")!, artwork: .sunset),
    NewsroomArticle(date: "DEC 02", headline: "Exec Club Applications Are Open (Again)", url: URL(string: "https://poolsuite.net")!, artwork: .pool),
    NewsroomArticle(date: "NOV 27", headline: "Six Mixtapes For Peak Pool Season", url: URL(string: "https://poolsuite.net")!, artwork: .palm),
    NewsroomArticle(date: "NOV 21", headline: "In Praise of the Two-Minute Track Intro", url: URL(string: "https://poolsuite.net")!, artwork: .disco),
    NewsroomArticle(date: "NOV 15", headline: "Notes From a Poolside Listening Session", url: URL(string: "https://poolsuite.net")!, artwork: .sunset)
]

/// 35mm film-frame thumbnail: black border, orange edge markings, tiny grain.
struct FilmThumb: View {
    var kind: NewsroomArticle.ArtworkKind
    var size: CGFloat = 80

    var body: some View {
        Canvas { context, size in
            let w = size.width, h = size.height
            // film base
            context.fill(Path(CGRect(x: 0, y: 0, width: w, height: h)), with: .color(.black))
            // image window
            let inX: CGFloat = 7, inY: CGFloat = 12
            let img = CGRect(x: inX, y: inY, width: w - inX * 2, height: h - inY * 2)
            drawScene(&context, in: img, kind: kind)
            // sprocket holes top + bottom
            var x: CGFloat = 6
            while x < w - 4 {
                let hole = CGRect(x: x, y: 2.5, width: 5, height: 5)
                let hole2 = CGRect(x: x, y: h - 7.5, width: 5, height: 5)
                context.fill(Path(roundedRect: hole, cornerRadius: 1), with: .color(.white))
                context.fill(Path(roundedRect: hole2, cornerRadius: 1), with: .color(.white))
                x += 11
            }
            // edge markings
            let mark = Text("PRO 400H  ▸ 12A")
                .font(.system(size: 4.5, weight: .bold, design: .monospaced))
                .foregroundColor(Color(hex: "E8A33D"))
            context.draw(mark, at: CGPoint(x: w - 3, y: 6), anchor: .trailing)
            context.draw(mark, at: CGPoint(x: w - 3, y: h - 6), anchor: .trailing)
            // frame corners
            for corner in [CGPoint(x: inX, y: inY), CGPoint(x: w - inX, y: inY), CGPoint(x: inX, y: h - inY), CGPoint(x: w - inX, y: h - inY)] {
                context.fill(Path(CGRect(x: corner.x - 1, y: corner.y - 1, width: 2.5, height: 2.5)), with: .color(Color(hex: "E8A33D").opacity(0.9)))
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
        .accessibilityHidden(true)
    }

    private func drawScene(_ ctx: inout GraphicsContext, in rect: CGRect, kind: NewsroomArticle.ArtworkKind) {
        switch kind {
        case .sunset:
            ctx.fill(Path(rect), with: .linearGradient(
                Gradient(colors: [Color(hex: "2E1A4E"), Color(hex: "B5443F"), Color(hex: "F7A94E")]),
                startPoint: CGPoint(x: rect.midX, y: rect.minY),
                endPoint: CGPoint(x: rect.midX, y: rect.maxY)))
            ctx.fill(Path(ellipseIn: CGRect(x: rect.midX - rect.width * 0.2, y: rect.midY - rect.height * 0.28,
                                            width: rect.width * 0.4, height: rect.width * 0.4)),
                     with: .color(Color(hex: "FFD23F")))
            ctx.fill(Path(CGRect(x: rect.minX, y: rect.midY + rect.height * 0.1, width: rect.width, height: rect.height)),
                     with: .color(.black.opacity(0.55)))
        case .pool:
            ctx.fill(Path(rect), with: .color(Color(hex: "35A7B5")))
            for i in 0..<5 {
                let y = rect.minY + rect.height * (0.2 + CGFloat(i) * 0.2)
                ctx.stroke(Path { p in
                    p.move(to: CGPoint(x: rect.minX, y: y))
                    p.addQuadCurve(to: CGPoint(x: rect.maxX, y: y), control: CGPoint(x: rect.midX, y: y - 6))
                }, with: .color(.white.opacity(0.75)), lineWidth: 2)
            }
            ctx.fill(Path(ellipseIn: CGRect(x: rect.midX - 9, y: rect.minY + 4, width: 18, height: 18)),
                     with: .color(Color(hex: "FFD9B3")))
        case .palm:
            ctx.fill(Path(rect), with: .color(Color(hex: "6E2A56")))
            ctx.fill(Path(ellipseIn: CGRect(x: rect.midX - rect.width * 0.42, y: rect.midY - rect.height * 0.18,
                                            width: rect.width * 0.84, height: rect.height * 0.6)),
                     with: .color(Color(hex: "F7A94E")))
            var trunk = Path()
            trunk.move(to: CGPoint(x: rect.midX, y: rect.maxY))
            trunk.addQuadCurve(to: CGPoint(x: rect.midX + 6, y: rect.minY + 12),
                               control: CGPoint(x: rect.midX - 2, y: rect.midY))
            ctx.stroke(trunk, with: .color(.black), lineWidth: 3.5)
            for dx in [-1.0, -0.5, 0.1, 0.7, 1.2] {
                var f = Path()
                f.move(to: CGPoint(x: rect.midX + 6, y: rect.minY + 12))
                f.addLine(to: CGPoint(x: rect.midX + 6 + dx * 16, y: rect.minY + 4 + abs(dx) * 3))
                ctx.stroke(f, with: .color(.black), lineWidth: 2.5)
            }
        case .disco:
            ctx.fill(Path(rect), with: .color(Color(hex: "1A1A2E")))
            // disco ball
            let ball = CGRect(x: rect.midX - 11, y: rect.minY + 12, width: 22, height: 22)
            ctx.fill(Path(ellipseIn: ball), with: .color(Color(hex: "C9D6DF")))
            ctx.stroke(Path(ellipseIn: ball), with: .color(.black), lineWidth: 1)
            for i in 1..<4 {
                let y = ball.minY + CGFloat(i) * 5.5
                ctx.stroke(Path { p in p.move(to: CGPoint(x: ball.minX, y: y)); p.addLine(to: CGPoint(x: ball.maxX, y: y)) },
                           with: .color(.black.opacity(0.7)), lineWidth: 0.8)
            }
            // light shafts
            ctx.fill(Path(CGRect(x: rect.minX + 4, y: rect.minY, width: 6, height: rect.height)),
                     with: .linearGradient(Gradient(colors: [Color(hex: "FF5CA8").opacity(0.8), .clear]),
                                           startPoint: CGPoint(x: 0, y: rect.minY), endPoint: CGPoint(x: 0, y: rect.maxY)))
            ctx.fill(Path(CGRect(x: rect.maxX - 10, y: rect.minY, width: 6, height: rect.height)),
                     with: .linearGradient(Gradient(colors: [Color(hex: "46B8B0").opacity(0.8), .clear]),
                                           startPoint: CGPoint(x: 0, y: rect.minY), endPoint: CGPoint(x: 0, y: rect.maxY)))
        }
        // grain
        var rng = SystemRandomNumberGenerator()
        for _ in 0..<160 {
            let x = CGFloat.random(in: rect.minX...rect.maxX, using: &rng)
            let y = CGFloat.random(in: rect.minY...rect.maxY, using: &rng)
            ctx.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 0.7, height: 0.7)),
                     with: .color(.white.opacity(0.35)))
        }
    }
}


struct NewsroomScreen: View {
    @State private var showSettings = false
    @State private var showTheme = false
    @State private var showRemote = false

    var body: some View {
        ZStack {
            PaperBackground()
            VStack(spacing: 0) {
                PoolsuiteTopBar(
                    center: .title("NEWSROOM"),
                    onSettings: { showSettings = true },
                    onTheme: { showTheme = true },
                    onRemote: { showRemote = true }
                )
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        ForEach(sampleArticles) { article in
                            articleRow(article)
                            Hairline()
                        }
                        Color.clear.frame(height: 24)
                    }
                    .padding(.horizontal, Poolsuite.Layout.margin)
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
    }

    @ViewBuilder
    private func articleRow(_ article: NewsroomArticle) -> some View {
        Link(destination: article.url ?? URL(string: "https://poolsuite.net")!) {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(article.date)
                        .font(Poolsuite.Fonts.pixel(11))
                        .foregroundStyle(Poolsuite.pal.inkMuted)
                        .tracking(1)
                    Text(article.headline)
                        .font(Poolsuite.Fonts.display(20))
                        .foregroundStyle(Poolsuite.pal.ink)
                        .multilineTextAlignment(.leading)
                        .lineLimit(3)
                        .minimumScaleFactor(0.8)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                FilmThumb(kind: article.artwork, size: 80)
            }
            .padding(.vertical, 13)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(article.date): \(article.headline)")
    }
}