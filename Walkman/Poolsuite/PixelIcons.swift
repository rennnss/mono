import SwiftUI

/// Vector-drawn 1-bit glyphs in the spec's pixel style.
/// All icons are drawn on a 16x16 grid, single colour.
enum PixelGlyphKind {
    case martini, disc, envelope, gear, brush, speaker, heart, share, radio,
         play, stop, prev, next, sun
}

struct PixelGlyph: View {
    let kind: PixelGlyphKind
    var size: CGFloat = 20
    var color: Color = Poolsuite.pal.ink

    var body: some View {
        Canvas { context, size in
            let s = min(size.width, size.height) / 16
            context.scaleBy(x: s, y: s)
            draw(in: &context)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    private func pt(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: x, y: y) }

    private func fill(_ ctx: inout GraphicsContext, _ points: [CGPoint], _ c: Color) {
        var p = Path()
        p.move(to: points[0])
        for pt in points.dropFirst() { p.addLine(to: pt) }
        p.closeSubpath()
        ctx.fill(p, with: .color(c))
    }

    private func bar(_ ctx: inout GraphicsContext, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ c: Color) {
        ctx.fill(Path(CGRect(x: x, y: y, width: w, height: h)), with: .color(c))
    }

    private func draw(in ctxIn: inout GraphicsContext) {
        var ctx = ctxIn
        let c = color
        switch kind {
        case .play:
            fill(&ctx, [pt(5, 3.5), pt(12.5, 8), pt(5, 12.5)], c)
        case .stop:
            bar(&ctx, 4, 4, 8, 8, c)
        case .prev:
            fill(&ctx, [pt(11, 4), pt(4.5, 8), pt(11, 12)], c)
            bar(&ctx, 3, 4, 1.8, 8, c)
        case .next:
            fill(&ctx, [pt(5, 4), pt(11.5, 8), pt(5, 12)], c)
            bar(&ctx, 11.2, 4, 1.8, 8, c)
        case .martini:
            var p = Path()
            p.move(to: pt(2.5, 3.5)); p.addLine(to: pt(13.5, 3.5)); p.addLine(to: pt(8, 8.6)); p.closeSubpath()
            ctx.stroke(p, with: .color(c), style: StrokeStyle(lineWidth: 1.6, lineJoin: .round))
            bar(&ctx, 7.2, 8.6, 1.6, 3.6, c)
            bar(&ctx, 4.6, 12.2, 6.8, 1.6, c)
        case .disc:
            var outer = Path()
            outer.addEllipse(in: CGRect(x: 1.5, y: 1.5, width: 13, height: 13))
            outer.addEllipse(in: CGRect(x: 5.4, y: 5.4, width: 5.2, height: 5.2))
            ctx.fill(outer, with: .color(c), style: FillStyle(eoFill: true))
            ctx.fill(Path(ellipseIn: CGRect(x: 7.1, y: 7.1, width: 1.8, height: 1.8)), with: .color(c))
            var shine = Path()
            shine.addArc(center: pt(8, 8), radius: 5.4, startAngle: .degrees(200), endAngle: .degrees(260), clockwise: false)
            ctx.stroke(shine, with: .color(c.opacity(0.9)), style: StrokeStyle(lineWidth: 1.2, dash: [1.4, 1.6]))
        case .envelope:
            let rect = Path(roundedRect: CGRect(x: 1.8, y: 4, width: 12.4, height: 9), cornerRadius: 1)
            ctx.stroke(rect, with: .color(c), style: StrokeStyle(lineWidth: 1.6, lineJoin: .round))
            var v = Path()
            v.move(to: pt(2.6, 5.4)); v.addLine(to: pt(8, 10)); v.addLine(to: pt(13.4, 5.4))
            ctx.stroke(v, with: .color(c), style: StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round))
        case .gear:
            for i in 0..<8 {
                let angle = Double(i) * .pi / 4
                ctx.drawLayer { layer in
                    layer.translateBy(x: 8, y: 8)
                    layer.rotate(by: .radians(angle))
                    layer.fill(Path(CGRect(x: -1.5, y: -7.6, width: 3, height: 3.4)), with: .color(c))
                }
            }
            var ring = Path()
            ring.addEllipse(in: CGRect(x: 2.6, y: 2.6, width: 10.8, height: 10.8))
            ring.addEllipse(in: CGRect(x: 5.9, y: 5.9, width: 4.2, height: 4.2))
            ctx.fill(ring, with: .color(c), style: FillStyle(eoFill: true))
        case .brush:
            ctx.drawLayer { layer in
                layer.translateBy(x: 8, y: 8)
                layer.rotate(by: .degrees(45))
                layer.fill(Path(CGRect(x: -1.4, y: -7.2, width: 2.8, height: 5.2)), with: .color(c))
                layer.fill(Path(CGRect(x: -1.7, y: -2.2, width: 3.4, height: 1.6)), with: .color(c))
                var t = Path()
                t.move(to: pt(-1.7, -0.6)); t.addLine(to: pt(1.7, -0.6)); t.addLine(to: pt(0, 6.4)); t.closeSubpath()
                layer.fill(t, with: .color(c))
            }
        case .speaker:
            ctx.fill(Path(roundedRect: CGRect(x: 4.4, y: 1.4, width: 7.2, height: 13.2), cornerRadius: 1.4), with: .color(c))
            ctx.fill(Path(ellipseIn: CGRect(x: 6.2, y: 3.4, width: 3.6, height: 3.6)), with: .color(Poolsuite.pal.background))
            ctx.fill(Path(ellipseIn: CGRect(x: 6.4, y: 8.6, width: 3.2, height: 3.2)), with: .color(Poolsuite.pal.background))
            ctx.fill(Path(ellipseIn: CGRect(x: 7.2, y: 4.2, width: 2, height: 2)), with: .color(c))
            ctx.fill(Path(ellipseIn: CGRect(x: 7.3, y: 9.5, width: 1.8, height: 1.8)), with: .color(c))
        case .heart:
            var p = Path()
            p.move(to: pt(8, 13.2))
            p.addCurve(to: pt(1.4, 6.6), control1: pt(3.4, 10.4), control2: pt(1.4, 8.4))
            p.addCurve(to: pt(4.6, 2.4), control1: pt(1.4, 4.6), control2: pt(3.4, 2.6))
            p.addCurve(to: pt(8, 5.2), control1: pt(5.9, 2.4), control2: pt(7.1, 3.4))
            p.addCurve(to: pt(11.4, 2.4), control1: pt(8.9, 3.4), control2: pt(10.1, 2.4))
            p.addCurve(to: pt(14.6, 6.6), control1: pt(12.6, 2.6), control2: pt(14.6, 4.6))
            p.addCurve(to: pt(8, 13.2), control1: pt(14.6, 8.4), control2: pt(12.6, 10.4))
            p.closeSubpath()
            ctx.fill(p, with: .color(c))
        case .share:
            var t = Path()
            t.move(to: pt(8, 1.8)); t.addLine(to: pt(4.6, 5.2)); t.addLine(to: pt(6.4, 5.2))
            t.addLine(to: pt(6.4, 9.2)); t.addLine(to: pt(9.6, 9.2)); t.addLine(to: pt(9.6, 5.2)); t.addLine(to: pt(11.4, 5.2))
            t.closeSubpath()
            ctx.fill(t, with: .color(c))
            var box = Path()
            box.move(to: pt(3, 8.6)); box.addLine(to: pt(3, 14.2)); box.addLine(to: pt(13, 14.2)); box.addLine(to: pt(13, 8.6))
            ctx.stroke(box, with: .color(c), style: StrokeStyle(lineWidth: 1.6, lineJoin: .round))
        case .radio:
            ctx.stroke(Path(roundedRect: CGRect(x: 1.5, y: 5.2, width: 13, height: 8.6), cornerRadius: 1.2),
                       with: .color(c), style: StrokeStyle(lineWidth: 1.6, lineJoin: .round))
            var ant = Path(); ant.move(to: pt(4, 5.2)); ant.addLine(to: pt(11.5, 1.6))
            ctx.stroke(ant, with: .color(c), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
            ctx.fill(Path(ellipseIn: CGRect(x: 4, y: 8.4, width: 3.4, height: 3.4)), with: .color(c))
            bar(&ctx, 9.4, 8, 3.6, 1.2, c)
            bar(&ctx, 9.4, 10.8, 3.6, 1.2, c)
        case .sun:
            ctx.fill(Path(ellipseIn: CGRect(x: 4.4, y: 4.4, width: 7.2, height: 7.2)), with: .color(c))
            for i in 0..<8 {
                let a = Double(i) * .pi / 4
                let cx = 8 + cos(a) * 6.6, cy = 8 + sin(a) * 6.6
                ctx.fill(Path(ellipseIn: CGRect(x: cx - 0.9, y: cy - 0.9, width: 1.8, height: 1.8)), with: .color(c))
            }
        }
    }
}
