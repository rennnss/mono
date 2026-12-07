import SwiftUI

/// Playful member-card generator in the spirit of poolside-club culture.
/// Word lists are original; the card visual is drawn with SwiftUI shapes.
struct MemberCardScreen: View {
    @State private var name: String = "RENNS"
    @State private var titleIndex: Int = 0
    @State private var execClub = true
    @State private var memberNo: String = MemberCardScreen.makeMemberNumber()

    private static let settings = [
        "Rooftop", "Cabana Row", "Sun Deck", "Poolside", "Penthouse", "Palm Court",
        "Pool Bar", "Tiki Deck", "Vista", "Cabana", "Marina", "Hibiscus"
    ]
    private static let subjects = [
        "Aperitivo", "Spritz", "Limoncello", "Negroni", "Paloma", "Vermouth",
        "Champagne", "Espresso Martini", "Daiquiri", "Highball", "Cooler", "Sorbet"
    ]
    private static let roles = [
        "Specialist", "Connoisseur", "Curator", "Ambassador", "Steward",
        "Advisor", "Keeper", "Director", "Sommelier", "Tastemaker"
    ]

    private var memberTitle: String {
        let s = Self.settings[titleIndex % Self.settings.count]
        let sub = Self.subjects[(titleIndex * 7 + 3) % Self.subjects.count]
        let r = Self.roles[(titleIndex * 5 + 1) % Self.roles.count]
        return "\(s) \(sub) \(r)".uppercased()
    }

    var body: some View {
        ZStack {
            PaperBackground()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    header
                    memberCard
                    controls
                }
                .padding(16)
            }
        }
    }

    private var header: some View {
        VStack(spacing: 2) {
            Text("CREATE YOUR")
                .font(Poolsuite.Fonts.mono(11))
                .tracking(4)
                .foregroundStyle(Poolsuite.Color.ink.opacity(0.65))
            Text("MEMBER CARD")
                .font(Poolsuite.Fonts.display(28))
                .tracking(3)
                .foregroundStyle(Poolsuite.Color.ink)
        }
        .padding(.top, 12)
    }

    private var memberCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Poolsuite.Color.ink)
            VStack(spacing: 0) {
                HStack {
                    VStack(alignment: .leading, spacing: 1) {
                        Text("POOLSUITE")
                            .font(Poolsuite.Fonts.display(20))
                            .tracking(6)
                            .foregroundStyle(Poolsuite.Color.paper)
                        Text("MEMBER IN GOOD STANDING")
                            .font(Poolsuite.Fonts.mono(6.5))
                            .tracking(1.5)
                            .foregroundStyle(Poolsuite.Color.mint)
                    }
                    Spacer()
                    PalmGlyph(color: Poolsuite.Color.mint)
                        .frame(width: 44, height: 44)
                }
                .padding(.horizontal, 18)
                .padding(.top, 16)

                Spacer(minLength: 8)

                VStack(spacing: 2) {
                    Text(displayName)
                        .font(Poolsuite.Fonts.display(22))
                        .tracking(2)
                        .foregroundStyle(Poolsuite.Color.paper)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text(memberTitle)
                        .font(Poolsuite.Fonts.mono(9))
                        .tracking(1.2)
                        .foregroundStyle(Poolsuite.Color.cream)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .padding(.horizontal, 14)
                }

                Spacer(minLength: 8)

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("MEMBER NO.")
                            .font(Poolsuite.Fonts.mono(6.5))
                            .foregroundStyle(Poolsuite.Color.paper.opacity(0.6))
                        Text(memberNo)
                            .font(Poolsuite.Fonts.mono(13))
                            .foregroundStyle(Poolsuite.Color.paper)
                    }
                    Spacer()
                    if execClub {
                        Text("EXEC CLUB")
                            .font(Poolsuite.Fonts.mono(11))
                            .tracking(2)
                            .foregroundStyle(Poolsuite.Color.ink)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Poolsuite.Color.cream)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(Poolsuite.Color.cream, lineWidth: 1))
                    } else {
                        Text("GENERAL ADMISSION")
                            .font(Poolsuite.Fonts.mono(8))
                            .tracking(1.5)
                            .foregroundStyle(Poolsuite.Color.paper.opacity(0.7))
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 16)
            }
        }
        .frame(height: 210)
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Poolsuite.Color.ink, lineWidth: 3))
        .shadow(color: Poolsuite.Color.ink.opacity(0.9), radius: 0, x: 5, y: 5)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Member card for \(displayName), \(memberTitle.lowercased())")
    }

    private var controls: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                Text("NAME")
                    .font(Poolsuite.Fonts.mono(10))
                    .tracking(2)
                    .foregroundStyle(Poolsuite.Color.ink.opacity(0.7))
                TextField("Your name", text: $name)
                    .textInputAutocapitalization(.characters)
                    .font(Poolsuite.Fonts.display(16))
                    .foregroundStyle(Poolsuite.Color.ink)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Poolsuite.Color.ink, lineWidth: 2))
            }

            HStack(spacing: 10) {
                Button {
                    withAnimation(.snappy) { titleIndex += 1 }
                } label: {
                    Label("SHUFFLE TITLE", systemImage: "shuffle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PoolsuiteButtonStyle(fill: Poolsuite.Color.cream))

                Button {
                    withAnimation(.snappy) { memberNo = Self.makeMemberNumber() }
                } label: {
                    Label("RENEW №", systemImage: "arrow.clockwise")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PoolsuiteButtonStyle(fill: Poolsuite.Color.mint))
            }

            Toggle(isOn: $execClub) {
                Text("EXEC CLUB STATUS")
                    .font(Poolsuite.Fonts.mono(11))
                    .tracking(1.5)
                    .foregroundStyle(Poolsuite.Color.ink)
            }
            .tint(Poolsuite.Color.okGreen)
            .padding(12)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Poolsuite.Color.ink, lineWidth: 2))

            ShareLink(item: shareText) {
                Label("SHARE CARD", systemImage: "square.and.arrow.up")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(PoolsuiteButtonStyle(fill: Poolsuite.Color.salmon))
        }
    }

    private var displayName: String {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? "MEMBER" : trimmed.uppercased()
    }

    private var shareText: String {
        "\(displayName) — \(memberTitle) · Poolsuite Member № \(memberNo)\(execClub ? " · EXEC CLUB" : "")"
    }

    private static func makeMemberNumber() -> String {
        String(format: "PS-%04d-%04d", Int.random(in: 1000...9999), Int.random(in: 0...9999))
    }
}
