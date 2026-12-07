import SwiftUI

/// Splash (spec §5): near-black screen, dithered checker, pixel phone,
/// "Poolsuite / Cellular 2.0", small footer. Shown once per launch.
struct SplashView: View {
    var body: some View {
        ZStack {
            Color(hex: "0E0E0E").ignoresSafeArea()
            Canvas { context, size in
                let cell: CGFloat = 4
                var row = 0
                var y: CGFloat = 0
                while y < size.height {
                    var col = 0
                    var x: CGFloat = 0
                    while x < size.width {
                        if (row + col) % 2 == 0 {
                            context.fill(Path(CGRect(x: x, y: y, width: cell, height: cell)),
                                         with: .color(.white.opacity(0.055)))
                        }
                        col += 1
                        x += cell
                    }
                    row += 1
                    y += cell
                }
            }
            .ignoresSafeArea()

            VStack(spacing: 18) {
                PhoneGlyph()
                    .frame(width: 64, height: 104)
                Text("Poolsuite")
                    .font(Poolsuite.Fonts.display(40))
                    .foregroundStyle(Color(hex: "F7E9E4"))
                Text("CELLULAR 2.0")
                    .font(Poolsuite.Fonts.pixel(13, bold: true))
                    .tracking(6)
                    .foregroundStyle(Color(hex: "F7E9E4").opacity(0.85))
            }

            VStack {
                Spacer()
                VStack(spacing: 6) {
                    CloudGlyph()
                        .frame(width: 34, height: 18)
                    Text("Powered by poolsuite.net")
                        .font(Poolsuite.Fonts.pixel(9))
                        .foregroundStyle(.white.opacity(0.65))
                }
                .padding(.bottom, 60)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Poolsuite Cellular 2.0. Loading.")
    }
}

/// Pixel mobile phone with smiling screen and keypad (original vector art, spec §5).
private struct PhoneGlyph: View {
    var body: some View {
        Canvas { context, size in
            let w = size.width, h = size.height
            let ink = Color(hex: "F7E9E4")
            let body = CGRect(x: w * 0.08, y: 0, width: w * 0.84, height: h)
            var shell = Path()
            shell.addRoundedRect(in: body, cornerSize: CGSize(width: 10, height: 10))
            context.stroke(shell, with: .color(ink), lineWidth: 3.5)
            context.fill(Path(CGRect(x: w * 0.42, y: h * 0.045, width: w * 0.16, height: 2.5)), with: .color(ink))
            let screen = CGRect(x: w * 0.16, y: h * 0.1, width: w * 0.68, height: h * 0.46)
            context.stroke(Path(screen), with: .color(ink), lineWidth: 2.5)
            context.fill(Path(ellipseIn: CGRect(x: w * 0.30, y: h * 0.22, width: 5, height: 5)), with: .color(ink))
            context.fill(Path(ellipseIn: CGRect(x: w * 0.55, y: h * 0.22, width: 5, height: 5)), with: .color(ink))
            var smile = Path()
            smile.move(to: CGPoint(x: w * 0.33, y: h * 0.36))
            smile.addQuadCurve(to: CGPoint(x: w * 0.67, y: h * 0.36),
                               control: CGPoint(x: w * 0.5, y: h * 0.47))
            context.stroke(smile, with: .color(ink), lineWidth: 2.5)
            for row in 0..<3 {
                for col in 0..<3 {
                    let x = w * (0.30 + CGFloat(col) * 0.20)
                    let y = h * (0.64 + CGFloat(row) * 0.11)
                    context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 4.5, height: 4.5)), with: .color(ink))
                }
            }
        }
    }
}

/// Tiny cloud with broadcast bars for the footer.
private struct CloudGlyph: View {
    var body: some View {
        Canvas { context, size in
            let c = Color.white.opacity(0.7)
            var cloud = Path()
            cloud.addEllipse(in: CGRect(x: 0, y: 6, width: 14, height: 8))
            cloud.addEllipse(in: CGRect(x: 8, y: 3, width: 14, height: 10))
            cloud.addEllipse(in: CGRect(x: 17, y: 6, width: 14, height: 8))
            context.fill(cloud, with: .color(c))
            for i in 0..<3 {
                let x = size.width + 3 + CGFloat(i) * 5
                context.fill(Path(CGRect(x: x, y: size.height - CGFloat(4 + i * 3), width: 3, height: CGFloat(4 + i * 3))), with: .color(c))
            }
        }
    }
}
