import SwiftUI
import UIKit

/// Dithered 80s poolside-sunset scene for the TV panel (spec §6.2).
/// Original vector artwork — sun with scanline cuts, sea, palm silhouettes,
/// halftone dots and scanlines on top. No photographic assets.
struct DitheredSunsetView: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                LinearGradient(colors: [
                    Color(hex: "2E1A4E"), Color(hex: "6E2A56"),
                    Color(hex: "B5443F"), Color(hex: "E2703A"), Color(hex: "F7A94E")
                ], startPoint: .top, endPoint: .center)
                VStack {
                    Spacer()
                    LinearGradient(colors: [
                        Color(hex: "F7A94E"), Color(hex: "C65B3F"),
                        Color(hex: "5A2A44"), Color(hex: "241A33")
                    ], startPoint: .top, endPoint: .bottom)
                    .frame(height: h * 0.42)
                }
                Canvas { context, size in
                    let sunR = size.width * 0.30
                    let sunCenter = CGPoint(x: size.width / 2, y: size.height * 0.52)
                    context.fill(Path(ellipseIn: CGRect(x: sunCenter.x - sunR, y: sunCenter.y - sunR, width: sunR * 2, height: sunR * 2)),
                                 with: .color(Color(hex: "FFD23F")))
                    var y = sunCenter.y - sunR * 0.05
                    var gap: CGFloat = 2
                    while y < sunCenter.y + sunR {
                        context.fill(Path(CGRect(x: sunCenter.x - sunR - 4, y: y, width: sunR * 2 + 8, height: gap)),
                                     with: .color(Color(hex: "6E2A56")))
                        y += gap + 7
                        gap += 1.6
                    }
                    let colW = size.width * 0.16
                    var ry = size.height * 0.56
                    var i = 0
                    while ry < size.height - 6 {
                        let rowH: CGFloat = [4, 3, 5, 3, 6][i % 5]
                        let inset = CGFloat(i) * 2.2
                        context.fill(Path(CGRect(x: size.width / 2 - colW / 2 + inset / 2, y: ry, width: colW - inset, height: rowH)),
                                     with: .color(Color(hex: "FFD23F").opacity(max(0.15, 0.75 - Double(i) * 0.07))))
                        ry += rowH + 5
                        i += 1
                    }
                    drawPalm(&context, at: CGPoint(x: size.width * 0.16, y: size.height * 0.62), scale: size.height / 180, color: Color(hex: "14101F"))
                    drawPalm(&context, at: CGPoint(x: size.width * 0.88, y: size.height * 0.60), scale: size.height / 200, color: Color(hex: "14101F"), flip: true)
                    var bx: CGFloat = 0
                    let heights: [CGFloat] = [0.020, 0.038, 0.026, 0.052, 0.033, 0.044, 0.018, 0.030]
                    for hh in heights {
                        let bw = w / CGFloat(heights.count)
                        context.fill(Path(CGRect(x: bx, y: size.height * 0.575 - size.height * hh, width: bw * 0.72, height: size.height * hh)),
                                     with: .color(Color(hex: "1C1330")))
                        bx += bw
                    }
                }
                // halftone dots
                Canvas { context, size in
                    let step: CGFloat = 5
                    var yy: CGFloat = 0
                    var row = 0
                    while yy < size.height {
                        var xx: CGFloat = (row % 2 == 0) ? 0 : step / 2
                        while xx < size.width {
                            context.fill(Path(ellipseIn: CGRect(x: xx, y: yy, width: 1.1, height: 1.1)),
                                         with: .color(.white.opacity(0.10)))
                            xx += step
                        }
                        yy += step
                        row += 1
                    }
                }
                // scanlines
                Canvas { context, size in
                    var yy: CGFloat = 0
                    while yy < size.height {
                        context.fill(Path(CGRect(x: 0, y: yy, width: size.width, height: 1)),
                                     with: .color(.black.opacity(0.16)))
                        yy += 3
                    }
                }
                // vignette
                RadialGradient(colors: [.clear, .black.opacity(0.35)], center: .center, startRadius: min(w, h) * 0.36, endRadius: max(w, h) * 0.72)
            }
        }
        .clipped()
        .accessibilityHidden(true)
    }

    private func drawPalm(_ ctx: inout GraphicsContext, at origin: CGPoint, scale: CGFloat, color: Color, flip: Bool = false) {
        var p = Path()
        let dir: CGFloat = flip ? -1 : 1
        p.move(to: origin)
        p.addQuadCurve(to: CGPoint(x: origin.x + 10 * dir * scale, y: origin.y - 52 * scale),
                       control: CGPoint(x: origin.x + 2 * dir * scale, y: origin.y - 26 * scale))
        ctx.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: 4.2 * scale, lineCap: .round))
        let top = CGPoint(x: origin.x + 10 * dir * scale, y: origin.y - 52 * scale)
        let fronds: [(CGFloat, CGFloat)] = [(-22, -10), (-14, -18), (0, -20), (14, -18), (22, -9)]
        for (dx, dy) in fronds {
            var f = Path()
            f.move(to: top)
            f.addQuadCurve(to: CGPoint(x: top.x + dx * scale, y: top.y + (-dy) * scale * 0.4 + 6 * scale),
                           control: CGPoint(x: top.x + dx * 0.6 * scale, y: top.y + dy * scale))
            ctx.stroke(f, with: .color(color), style: StrokeStyle(lineWidth: 3.4 * scale, lineCap: .round))
        }
    }
}

/// POOL TV overlay: white block letters + script pink "TV".
struct PoolTVLogo: View {
    var body: some View {
        HStack(alignment: .lastTextBaseline, spacing: 3) {
            Text("POOL")
                .font(.custom("Georgia-Bold", size: 21).width(.condensed))
                .foregroundStyle(.white)
                .shadow(color: .black, radius: 0, x: 1.5, y: 1.5)
            Text("TV")
                .font(Poolsuite.Fonts.script(23))
                .foregroundStyle(Color(hex: "FF5CA8"))
                .rotationEffect(.degrees(-7))
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 2)
        .accessibilityLabel("Pool TV")
    }
}

/// Rotating vinyl (spec §7.2). Album art now fills the whole disc when present;
/// spins at display refresh rate via TimelineView while playing.
struct VinylHero: View {
    var isPlaying: Bool
    var diameter: CGFloat
    var labelText: String
    var artwork: UIImage? = nil

    @State private var frozenAngle: Double = 0

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 120.0, paused: !isPlaying)) { timeline in
            vinyl(angle: angle(at: timeline.date))
        }
        .onChange(of: isPlaying) { _, playing in
            if !playing {
                frozenAngle = Date().timeIntervalSinceReferenceDate * 36
            }
        }
        .accessibilityLabel(isPlaying ? "Vinyl record, spinning" : "Vinyl record, paused")
        .accessibilityHint("Drag around the vinyl to scrub the track")
    }

    private func angle(at date: Date) -> Double {
        isPlaying ? date.timeIntervalSinceReferenceDate * 36 : frozenAngle
    }

    @ViewBuilder
    private func vinyl(angle: Double) -> some View {
        ZStack {
            // outer halo rings
            ForEach([1.09, 1.17, 1.25], id: \.self) { scale in
                Circle()
                    .stroke(Poolsuite.pal.ink.opacity(0.06), lineWidth: 1.5)
                    .frame(width: diameter * scale, height: diameter * scale)
            }
            // Rotating assembly
            ZStack {
                // Vinyl base (dark rim)
                Circle()
                    .fill(
                        AngularGradient(colors: [
                            Color(white: 0.11), Color(white: 0.22), Color(white: 0.09),
                            Color(white: 0.25), Color(white: 0.11), Color(white: 0.22), Color(white: 0.11)
                        ], center: .center)
                    )
                    .frame(width: diameter, height: diameter)
                    .overlay(Circle().stroke(Color.black, lineWidth: 3))
                // Full-disc artwork (or teal default label art)
                Group {
                    if let artwork {
                        Image(uiImage: artwork)
                            .resizable()
                            .scaledToFill()
                    } else {
                        ZStack {
                            RadialGradient(colors: [Color(hex: "BDEAE3"), Color(hex: "46B8B0"), Color(hex: "2E8B87")],
                                           center: .center, startRadius: 2, endRadius: diameter * 0.5)
                            Text(labelText)
                                .font(Poolsuite.Fonts.script(diameter * 0.09))
                                .foregroundStyle(Color(hex: "123A37").opacity(0.9))
                                .rotationEffect(.degrees(-12))
                                .minimumScaleFactor(0.6)
                                .lineLimit(1)
                        }
                    }
                }
                .frame(width: diameter * 0.94, height: diameter * 0.94)
                .clipShape(Circle())
                // Groove highlights over the artwork so it still reads as vinyl
                ForEach([0.86, 0.70, 0.54, 0.38] as [CGFloat], id: \.self) { s in
                    Circle()
                        .stroke(Color.white.opacity(0.10), lineWidth: 1.2)
                        .frame(width: diameter * s, height: diameter * s)
                }
                Circle()
                    .stroke(Color.black.opacity(0.35), lineWidth: 1.5)
                    .frame(width: diameter * 0.20, height: diameter * 0.20)
                // Specular sweep
                Circle()
                    .fill(AngularGradient(colors: [.clear, .white.opacity(0.22), .clear, .clear, .white.opacity(0.10), .clear],
                                          center: .center, startAngle: .degrees(0), endAngle: .degrees(360)))
                    .frame(width: diameter * 0.94, height: diameter * 0.94)
                    .blendMode(.screen)
                // Spindle
                Circle()
                    .fill(Color(hex: "141414"))
                    .frame(width: diameter * 0.085, height: diameter * 0.085)
                    .overlay(Circle().stroke(Color(hex: "565656"), lineWidth: 1.4))
                Circle()
                    .fill(Color(hex: "D8D4CC").opacity(0.9))
                    .frame(width: diameter * 0.028, height: diameter * 0.028)
            }
            .rotationEffect(.degrees(angle))
        }
    }
}
