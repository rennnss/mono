import SwiftUI

/// Original vector "poolside" scene in the spirit of the reference art:
/// striped beach umbrella, sea horizon and a palm — drawn with shapes only.
/// Used for the TV screen and as the default vinyl artwork.
struct PoolsideScene: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                // Sky
                LinearGradient(colors: [
                    Color(hex: "FBE7C8"), Color(hex: "F6C9A4"), Color(hex: "EFB08F")
                ], startPoint: .top, endPoint: .bottom)
                // Soft sun
                Circle()
                    .fill(Color(hex: "FFF3D6"))
                    .frame(width: w * 0.20, height: w * 0.20)
                    .position(x: w * 0.30, y: h * 0.24)
                    .blur(radius: 0.5)
                // Sea
                VStack(spacing: 0) {
                    Spacer()
                    ZStack {
                        LinearGradient(colors: [
                            Color(hex: "8FD3D2"), Color(hex: "3E9AA4"), Color(hex: "1F6E7E")
                        ], startPoint: .top, endPoint: .bottom)
                        // sun glints on the water
                        Canvas { context, size in
                            var y: CGFloat = size.height * 0.12
                            var i = 0
                            while y < size.height - 6 {
                                let rowWidth = size.width * (0.14 + Double(i) * 0.028)
                                let cx = size.width * 0.30
                                let rect = CGRect(x: cx - rowWidth / 2, y: y, width: rowWidth, height: 2.2)
                                context.fill(Path(roundedRect: rect, cornerRadius: 1.1),
                                             with: .color(.white.opacity(0.75 - Double(i) * 0.12)))
                                y += 7 + CGFloat(i) * 1.6
                                i += 1
                            }
                        }
                    }
                    .frame(height: h * 0.30)
                    // Sand
                    LinearGradient(colors: [Color(hex: "EBCDA3"), Color(hex: "D9AE7E")],
                                   startPoint: .top, endPoint: .bottom)
                        .frame(height: h * 0.22)
                }
                // Umbrella — alternating red / cream wedges
                Canvas { context, size in
                    let apex = CGPoint(x: size.width * 0.62, y: size.height * 0.52)
                    let halfW = size.width * 0.34
                    let depth = size.height * 0.30
                    let wedges = 9
                    for i in 0..<wedges {
                        let t0 = Double(i) / Double(wedges) - 0.5
                        let t1 = Double(i + 1) / Double(wedges) - 0.5
                        var p = Path()
                        p.move(to: apex)
                        p.addLine(to: CGPoint(x: apex.x + CGFloat(t0 * 2) * halfW, y: apex.y + depth))
                        p.addQuadCurve(to: CGPoint(x: apex.x + CGFloat(t1 * 2) * halfW, y: apex.y + depth),
                                       control: CGPoint(x: apex.x + CGFloat((t0 + t1) * halfW), y: apex.y + depth + depth * 0.16))
                        p.closeSubpath()
                        context.fill(p, with: .color(i % 2 == 0 ? Color(hex: "C4402F") : Color(hex: "F6EFDD")))
                    }
                    // rim
                    var rim = Path()
                    rim.move(to: CGPoint(x: apex.x - halfW, y: apex.y + depth))
                    rim.addQuadCurve(to: CGPoint(x: apex.x + halfW, y: apex.y + depth),
                                     control: CGPoint(x: apex.x, y: apex.y + depth * 1.17))
                    context.stroke(rim, with: .color(Color(hex: "8F2A1E")), lineWidth: 2)
                    // pole
                    var pole = Path()
                    pole.move(to: apex)
                    pole.addLine(to: CGPoint(x: apex.x + size.width * 0.02, y: size.height * 0.94))
                    context.stroke(pole, with: .color(Color(hex: "4A3A2E")), lineWidth: size.width * 0.012)
                }
                // Palm silhouette, right edge
                Canvas { context, size in
                    let bx = size.width * 0.90, by = size.height * 0.94
                    var trunk = Path()
                    trunk.move(to: CGPoint(x: bx, y: by))
                    trunk.addQuadCurve(to: CGPoint(x: bx - size.width * 0.045, y: size.height * 0.55),
                                       control: CGPoint(x: bx + size.width * 0.01, y: size.height * 0.75))
                    context.stroke(trunk, with: .color(Color(hex: "173A30")),
                                   style: StrokeStyle(lineWidth: size.width * 0.016, lineCap: .round))
                    let top = CGPoint(x: bx - size.width * 0.045, y: size.height * 0.55)
                    let fronds: [(CGFloat, CGFloat)] = [(-0.16, -0.035), (-0.12, -0.075), (-0.05, -0.095), (0.03, -0.085), (0.10, -0.05)]
                    for (dx, dy) in fronds {
                        var f = Path()
                        f.move(to: top)
                        f.addQuadCurve(to: CGPoint(x: top.x + dx * size.width, y: top.y + (-dy) * size.height * 0.35 + size.height * 0.03),
                                       control: CGPoint(x: top.x + dx * size.width * 0.5, y: top.y + dy * size.height * 0.8))
                        context.stroke(f, with: .color(Color(hex: "173A30")),
                                       style: StrokeStyle(lineWidth: size.width * 0.012, lineCap: .round))
                    }
                }
            }
            .clipped()
        }
        .accessibilityHidden(true)
    }
}
