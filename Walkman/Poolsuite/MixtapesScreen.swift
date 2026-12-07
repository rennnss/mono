import SwiftUI

struct Mixtape: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let blurb: String
    let spine: Color
    let label: Color
    let tapeNumber: Int
}

private let sampleMixtapes: [Mixtape] = [
    Mixtape(title: "Ultra-Summer Essentials", blurb: "Sun-melted disco & poolside funk for peak July.", spine: Color(hex: "F3C5C5"), label: Color(hex: "FAF4C6"), tapeNumber: 1),
    Mixtape(title: "Friday Nite Heat", blurb: "Late-night rooftop cuts, side A & B.", spine: Color(hex: "26292B"), label: Color(hex: "E4572E"), tapeNumber: 2),
    Mixtape(title: "Indie Summer", blurb: "Hazy guitars for lazy afternoons on the lounger.", spine: Color(hex: "BDEAE3"), label: Color(hex: "FAF4C6"), tapeNumber: 3),
    Mixtape(title: "Palm Court Jazz", blurb: "Brushed drums and upright bass by the shallow end.", spine: Color(hex: "A0E0D7"), label: Color(hex: "F7D5D5"), tapeNumber: 4),
    Mixtape(title: "Tiki Torch Grooves", blurb: "Exotica and cocktail-hour lounge, 1959 forever.", spine: Color(hex: "FAF4C6"), label: Color(hex: "F3C5C5"), tapeNumber: 5),
    Mixtape(title: "Sunset Boulevard Boogie", blurb: "Cruising the strip as the sky goes tangerine.", spine: Color(hex: "F7D5D5"), label: Color(hex: "26292B"), tapeNumber: 6)
]

/// A retro cassette rendered with shapes.
struct MixtapeCassetteView: View {
    var spine: Color
    var label: Color
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(spine)
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Poolsuite.Color.ink, lineWidth: 2.5))
            VStack(spacing: 0) {
                // label window
                ZStack {
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(label)
                        .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(Poolsuite.Color.ink, lineWidth: 1.5))
                    // tape window
                    HStack(spacing: 18) {
                        reel
                        Capsule()
                            .fill(Poolsuite.Color.ink.opacity(0.85))
                            .frame(width: 34, height: 8)
                        reel
                    }
                }
                .padding(.horizontal, 10)
                .frame(height: 64)
                .padding(.top, 10)
                Spacer(minLength: 6)
                HStack {
                    Rectangle().fill(Poolsuite.Color.ink).frame(width: 26, height: 4)
                    Spacer()
                    Rectangle().fill(Poolsuite.Color.ink).frame(width: 26, height: 4)
                }
                .padding(.horizontal, 10)
                .padding(.bottom, 8)
            }
        }
        .aspectRatio(1.6, contentMode: .fit)
    }

    private var reel: some View {
        ZStack {
            Circle().fill(Color.white).overlay(Circle().stroke(Poolsuite.Color.ink, lineWidth: 1.5))
            Circle().stroke(Poolsuite.Color.ink, lineWidth: 1.2).padding(6)
            Circle().fill(Poolsuite.Color.ink).frame(width: 4, height: 4)
        }
        .frame(width: 22, height: 22)
    }
}

struct MixtapesScreen: View {
    @State private var selected: Mixtape? = nil

    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        ZStack {
            PaperBackground()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    if let selected {
                        nowSpinningBanner(selected)
                    }
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(sampleMixtapes) { tape in
                            mixtapeCard(tape)
                        }
                    }
                }
                .padding(16)
            }
        }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("MIXTAPES")
                .font(Poolsuite.Fonts.display(26))
                .tracking(3)
                .foregroundStyle(Poolsuite.Color.ink)
            Spacer()
            Text("SIDE A / SIDE B")
                .font(Poolsuite.Fonts.mono(10))
                .tracking(1.5)
                .foregroundStyle(Poolsuite.Color.ink.opacity(0.6))
        }
        .padding(.top, 12)
    }

    private func mixtapeCard(_ tape: Mixtape) -> some View {
        Button {
            withAnimation(.snappy) { selected = (selected == tape ? nil : tape) }
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                MixtapeCassetteView(spine: tape.spine, label: tape.label)
                Text("No. \(tape.tapeNumber)")
                    .font(Poolsuite.Fonts.mono(9))
                    .tracking(2)
                    .foregroundStyle(Poolsuite.Color.ink.opacity(0.6))
                Text(tape.title)
                    .font(Poolsuite.Fonts.body(13, weight: .heavy))
                    .foregroundStyle(Poolsuite.Color.ink)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, minHeight: 34, alignment: .topLeading)
            }
            .padding(10)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Poolsuite.Color.ink, lineWidth: 2.5))
            .shadow(color: Poolsuite.Color.ink, radius: 0, x: 4, y: 4)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Mixtape \(tape.title)")
    }

    private func nowSpinningBanner(_ tape: Mixtape) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "opticaldisc.circle.fill")
                .font(.system(size: 30))
                .foregroundStyle(Poolsuite.Color.ink)
                .symbolEffect(.rotate, options: .repeating)
            VStack(alignment: .leading, spacing: 2) {
                Text("NOW SPINNING")
                    .font(Poolsuite.Fonts.mono(9))
                    .tracking(2)
                    .foregroundStyle(Poolsuite.Color.ink.opacity(0.6))
                Text(tape.title)
                    .font(Poolsuite.Fonts.body(14, weight: .heavy))
                    .foregroundStyle(Poolsuite.Color.ink)
                    .lineLimit(1)
                Text(tape.blurb)
                    .font(Poolsuite.Fonts.body(11, weight: .regular))
                    .foregroundStyle(Poolsuite.Color.ink.opacity(0.75))
                    .lineLimit(2)
            }
            Spacer()
        }
        .padding(12)
        .background(Poolsuite.Color.mint)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Poolsuite.Color.ink, lineWidth: 2))
    }
}
