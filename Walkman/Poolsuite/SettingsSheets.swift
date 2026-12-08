import SwiftUI
import AVKit

// MARK: - Square pixel checkbox toggle (spec §9: "pixel ON/OFF text, not green pill")
struct PixelToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button {
            Poolsuite.interact()
            configuration.isOn.toggle()
        } label: {
            HStack(spacing: 10) {
                configuration.label
                Spacer()
                Text(configuration.isOn ? "ON" : "OFF")
                    .font(Poolsuite.Fonts.pixel(11, bold: true))
                    .foregroundStyle(Poolsuite.pal.ink)
                    .frame(width: 36, alignment: .trailing)
                ZStack {
                    Rectangle()
                        .fill(configuration.isOn ? Poolsuite.pal.accent : Poolsuite.pal.background)
                        .frame(width: 22, height: 22)
                        .overlay(Rectangle().stroke(Poolsuite.pal.ink, lineWidth: 2))
                    if configuration.isOn {
                        Path { p in
                            p.move(to: CGPoint(x: 4, y: 11))
                            p.addLine(to: CGPoint(x: 9, y: 16))
                            p.addLine(to: CGPoint(x: 18, y: 4))
                        }
                        .stroke(Poolsuite.pal.ink, style: StrokeStyle(lineWidth: 2.4, lineCap: .square))
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Sheet scaffold
private struct SheetScaffold<Content: View>: View {
    let title: String
    @Environment(\ .dismiss) private var dismiss
    @ViewBuilder var content: () -> Content

    var body: some View {
        ZStack {
            Poolsuite.pal.background.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Text(title)
                        .font(Poolsuite.Fonts.display(22))
                        .foregroundStyle(Poolsuite.pal.ink)
                    Spacer()
                    Button {
                        Poolsuite.interact()
                        dismiss()
                    } label: {
                        PixelGlyph(kind: .stop, size: 18, color: Poolsuite.pal.ink)
                            .frame(width: 40, height: 40)
                            .overlay(Rectangle().stroke(Poolsuite.pal.ink, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Close")
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 10)
                .overlay(Rectangle().fill(Poolsuite.pal.ink).frame(height: 2), alignment: .bottom)
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) { content() }
                        .padding(18)
                }
            }
        }
    }
}

private func sheetLabel(_ text: String) -> some View {
    Text(text)
        .font(Poolsuite.Fonts.pixel(11, bold: true))
        .tracking(1.5)
        .foregroundStyle(Poolsuite.pal.inkMuted)
        .padding(.top, 6)
}

// MARK: - Settings (gear) — member card lives here per spec §5/§9

struct SettingsSheet: View {
    @AppStorage("poolsuite.sfx") private var sfxOn = true
    @AppStorage("poolsuite.haptics") private var hapticsOn = true
    @AppStorage("poolsuite.defaultChannel") private var defaultChannel: String = "live"
    @AppStorage("poolsuite.shuffle") private var shuffleOn: Bool = false
    @State private var name: String = "RENNS"
    @State private var titleIndex: Int = 0
    @State private var execClub = true
    @State private var memberNo: String = MemberCard.makeMemberNumber()

    var body: some View {
        SheetScaffold(title: "SETTINGS") {
            sheetLabel("MEMBER CARD")
            MemberCardView(name: $name, titleIndex: $titleIndex, execClub: $execClub, memberNo: $memberNo)
            HStack(spacing: 10) {
                Button {
                    Poolsuite.interact()
                    titleIndex += 1
                } label: {
                    HStack(spacing: 6) {
                        PixelGlyph(kind: .sun, size: 13, color: Poolsuite.pal.ink)
                        Text("SHUFFLE TITLE")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(PixelButtonStyle())
                Button {
                    Poolsuite.interact()
                    memberNo = MemberCard.makeMemberNumber()
                } label: {
                    Text("RENEW №").frame(maxWidth: .infinity)
                }
                .buttonStyle(PixelButtonStyle())
            }

            sheetLabel("PLAYBACK")
            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("DEFAULT CHANNEL")
                        .font(Poolsuite.Fonts.pixel(11, bold: true))
                        .foregroundStyle(Poolsuite.pal.ink)
                    HStack(spacing: 8) {
                        channelButton("POOLSUITE FM", value: "live")
                        channelButton("LOCAL LIBRARY", value: "library")
                    }
                    Text("Which channel the player opens on launch. You can switch any time from the channel dropdown.")
                        .font(.system(size: 11))
                        .foregroundStyle(Poolsuite.pal.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(12)
                Hairline()
                Toggle(isOn: $shuffleOn) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("SHUFFLE LOCAL TRACKS")
                            .font(Poolsuite.Fonts.pixel(12, bold: true))
                            .foregroundStyle(Poolsuite.pal.ink)
                        Text("Random order for your local library. The live radio is unaffected.")
                            .font(.system(size: 11))
                            .foregroundStyle(Poolsuite.pal.inkMuted)
                    }
                }
                .toggleStyle(PixelToggleStyle())
                .padding(12)
            }
            .background(Poolsuite.pal.background)
            .overlay(Rectangle().stroke(Poolsuite.pal.ink, lineWidth: 2))

            sheetLabel("SOUND & HAPTICS")
            VStack(spacing: 0) {
                Toggle(isOn: $sfxOn) {
                    Text("Click sounds")
                        .font(Poolsuite.Fonts.pixel(12, bold: true))
                        .foregroundStyle(Poolsuite.pal.ink)
                }
                .toggleStyle(PixelToggleStyle())
                .padding(13)
                Hairline()
                Toggle(isOn: $hapticsOn) {
                    Text("Haptics")
                        .font(Poolsuite.Fonts.pixel(12, bold: true))
                        .foregroundStyle(Poolsuite.pal.ink)
                }
                .toggleStyle(PixelToggleStyle())
                .padding(12)
            }
            .background(Poolsuite.pal.background)
            .overlay(Rectangle().stroke(Poolsuite.pal.ink, lineWidth: 2))

            sheetLabel("ABOUT")
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("MONO FOR POOLSUITE")
                        .font(Poolsuite.Fonts.pixel(11, bold: true))
                        .foregroundStyle(Poolsuite.pal.ink)
                    Spacer()
                    Text(appVersion)
                        .font(Poolsuite.Fonts.pixel(10))
                        .foregroundStyle(Poolsuite.pal.inkMuted)
                }
                Link("poolsuite.net", destination: URL(string: "https://poolsuite.net")!)
                    .font(Poolsuite.Fonts.pixel(10))
                    .foregroundStyle(Poolsuite.pal.ink)
                Text("A love letter to poolside radio, rebuilt from scratch. Not affiliated with Poolsuite.")
                    .font(.system(size: 12))
                    .foregroundStyle(Poolsuite.pal.inkMuted)
            }
            .padding(12)
            .overlay(Rectangle().stroke(Poolsuite.pal.ink, lineWidth: 2))
        }
    }

    private func channelButton(_ title: String, value: String) -> some View {
        let selected = defaultChannel == value
        return Button {
            Poolsuite.interact()
            defaultChannel = value
        } label: {
            HStack(spacing: 6) {
                if selected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .heavy))
                }
                Text(title)
            }
            .font(Poolsuite.Fonts.pixel(10, bold: true))
            .foregroundStyle(Poolsuite.pal.ink)
            .frame(maxWidth: .infinity, minHeight: 38)
            .background(selected ? Poolsuite.pal.accent : Poolsuite.pal.background)
            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous)
                .stroke(Poolsuite.pal.ink, lineWidth: 2))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? [.isSelected] : [])
    }

    private var appVersion: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "v\(v) (\(b))"
    }
}

// MARK: - Member card (restyled: 4pt radius, pixel type, no heavy shadow)

struct MemberCard {
    static let settings = [
        "Rooftop", "Cabana Row", "Sun Deck", "Poolside", "Penthouse", "Palm Court",
        "Pool Bar", "Tiki Deck", "Vista", "Cabana", "Marina", "Hibiscus"
    ]
    static let subjects = [
        "Aperitivo", "Spritz", "Limoncello", "Negroni", "Paloma", "Vermouth",
        "Champagne", "Espresso Martini", "Daiquiri", "Highball", "Cooler", "Sorbet"
    ]
    static let roles = [
        "Specialist", "Connoisseur", "Curator", "Ambassador", "Steward",
        "Advisor", "Keeper", "Director", "Sommelier", "Tastemaker"
    ]

    static func title(for index: Int) -> String {
        let s = settings[index % settings.count]
        let sub = subjects[(index * 7 + 3) % subjects.count]
        let r = roles[(index * 5 + 1) % roles.count]
        return "\(s) \(sub) \(r)".uppercased()
    }

    static func makeMemberNumber() -> String {
        String(format: "PS-%04d-%04d", Int.random(in: 1000...9999), Int.random(in: 0...9999))
    }
}

struct MemberCardView: View {
    @Binding var name: String
    @Binding var titleIndex: Int
    @Binding var execClub: Bool
    @Binding var memberNo: String

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Rectangle()
                    .fill(Color(hex: "141414"))
                VStack(spacing: 0) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 2) {
                            PoolsuiteLogo(size: 17)
                            Text("MEMBER IN GOOD STANDING")
                                .font(Poolsuite.Fonts.pixel(7))
                                .foregroundStyle(Poolsuite.pal.accent)
                                .tracking(1.2)
                        }
                        Spacer()
                        PalmGlyph(color: Poolsuite.pal.accent)
                            .frame(width: 40, height: 40)
                    }
                    .padding(.horizontal, 12)
                    .padding(.top, 12)

                    Spacer(minLength: 6)

                    VStack(spacing: 3) {
                        Text(displayName)
                            .font(Poolsuite.Fonts.pixel(17, bold: true))
                            .foregroundStyle(Color(hex: "F7E9E4"))
                            .lineLimit(1).minimumScaleFactor(0.6)
                        Text(MemberCard.title(for: titleIndex))
                            .font(Poolsuite.Fonts.pixel(8))
                            .foregroundStyle(Color(hex: "E8A33D"))
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                            .padding(.horizontal, 10)
                    }

                    Spacer(minLength: 6)

                    HStack(alignment: .bottom) {
                        VStack(alignment: .leading, spacing: 1) {
                            Text("MEMBER NO.")
                                .font(Poolsuite.Fonts.pixel(7))
                                .foregroundStyle(Color(hex: "8A8A8A"))
                            Text(memberNo)
                                .font(Poolsuite.Fonts.pixel(12, bold: true))
                                .foregroundStyle(Color(hex: "F7E9E4"))
                        }
                        Spacer()
                        Toggle(isOn: $execClub) {
                            Text("EXEC CLUB")
                                .font(Poolsuite.Fonts.pixel(8, bold: true))
                                .foregroundStyle(execClub ? Color(hex: "141414") : Color(hex: "8A8A8A"))
                        }
                        .toggleStyle(PixelToggleStyle.compact)
                        .frame(width: 118)
                        .padding(.leading, 8)
                        .padding(.vertical, 4)
                        .background(execClub ? Color(hex: "F7E9E4") : Color.clear)
                        .overlay(Rectangle().stroke(execClub ? Color(hex: "F7E9E4") : Color(hex: "8A8A8A"), lineWidth: 1.5))
                    }
                    .padding(.horizontal, 12)
                    .padding(.bottom, 12)
                }
            }
            .frame(height: 178)
            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).stroke(Poolsuite.pal.ink, lineWidth: 2))

            HStack(spacing: 8) {
                Text("NAME")
                    .font(Poolsuite.Fonts.pixel(9, bold: true))
                    .foregroundStyle(Poolsuite.pal.inkMuted)
                TextField("", text: $name, prompt: Text("YOUR NAME").font(Poolsuite.Fonts.pixel(11)))
                    .font(Poolsuite.Fonts.pixel(13, bold: true))
                    .textInputAutocapitalization(.characters)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 9)
                    .background(Poolsuite.pal.background)
                    .overlay(Rectangle().stroke(Poolsuite.pal.ink, lineWidth: 2))
            }

            ShareLink(item: shareText) {
                HStack(spacing: 8) {
                    PixelGlyph(kind: .share, size: 14, color: Poolsuite.pal.ink)
                    Text("SHARE CARD")
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(PixelButtonStyle())
        }
    }

    private var displayName: String {
        let t = name.trimmingCharacters(in: .whitespaces)
        return t.isEmpty ? "MEMBER" : t.uppercased()
    }

    private var shareText: String {
        "\(displayName) — \(MemberCard.title(for: titleIndex)) · Poolsuite Member № \(memberNo)\(execClub ? " · EXEC CLUB" : "")"
    }
}

// Compact toggle for the EXEC CLUB badge inside the dark card.
private extension PixelToggleStyle {
    static var compact: PixelToggleStyle { PixelToggleStyle() }
}

// MARK: - Theme picker

struct ThemeSheet: View {
    @AppStorage("poolsuite.skin") private var skinRaw = PoolsuiteSkin.cream.rawValue
    @Environment(\ .dismiss) private var dismiss

    var body: some View {
        SheetScaffold(title: "THEME") {
            sheetLabel("SKIN")
            ForEach(PoolsuiteSkin.allCases, id: \.self) { skin in
                Button {
                    Poolsuite.interact()
                    skinRaw = skin.rawValue
                } label: {
                    HStack(spacing: 12) {
                        swatch(for: skin)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(skin.title)
                                .font(Poolsuite.Fonts.pixel(13, bold: true))
                                .foregroundStyle(Poolsuite.pal.ink)
                            Text(skinDescription(skin))
                                .font(.system(size: 12))
                                .foregroundStyle(Poolsuite.pal.inkMuted)
                        }
                        Spacer()
                        if skinRaw == skin.rawValue {
                            Image(systemName: "checkmark.square.fill")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundStyle(Poolsuite.pal.ink)
                        } else {
                            Rectangle()
                                .stroke(Poolsuite.pal.ink, lineWidth: 2)
                                .frame(width: 20, height: 20)
                        }
                    }
                    .padding(12)
                    .overlay(Rectangle().stroke(skinRaw == skin.rawValue ? Poolsuite.pal.ink : Poolsuite.pal.hairline, lineWidth: 2))
                }
                .buttonStyle(.plain)
            }
            Text("Skins swap background, ink and accent tokens only — layout is identical.")
                .font(.system(size: 11))
                .foregroundStyle(Poolsuite.pal.inkMuted)
        }
    }

    private func skinDescription(_ skin: PoolsuiteSkin) -> String {
        switch skin {
        case .cream: return "Default warm paper, black ink"
        case .mint:  return "Pool-club mint with deep green ink"
        case .night: return "Projector-room dark"
        }
    }

    private func swatch(for skin: PoolsuiteSkin) -> some View {
        let p: PoolsuitePalette
        switch skin {
        case .cream: p = Skins.cream
        case .mint:  p = Skins.mint
        case .night: p = Skins.night
        }
        return ZStack {
            Rectangle().fill(p.background)
            Circle().fill(p.accent).frame(width: 18, height: 18).offset(x: -10, y: 4)
            Circle().fill(p.panel).frame(width: 14, height: 14).offset(x: 10, y: -4)
            Circle().fill(p.film).frame(width: 6, height: 6).offset(x: 2, y: 10)
        }
        .frame(width: 56, height: 40)
        .overlay(Rectangle().stroke(p.ink, lineWidth: 2))
        .clipShape(Rectangle())
    }
}

// MARK: - Remote / output picker

struct RemoteSheet: View {
    var body: some View {
        SheetScaffold(title: "OUTPUT") {
            sheetLabel("AIRPLAY & DEVICES")
            VStack(alignment: .leading, spacing: 10) {
                Text("Route audio between this phone, AirPlay speakers, and CarPlay. Uses the system route picker.")
                    .font(.system(size: 13))
                    .foregroundStyle(Poolsuite.pal.inkMuted)
                RoutePicker()
                    .frame(height: 44)
                    .tint(Poolsuite.pal.ink)
            }
            .padding(12)
            .overlay(Rectangle().stroke(Poolsuite.pal.ink, lineWidth: 2))
            Text("Tip: start playback first, then pick a device. Poolsuite will keep playing on the selected route.")
                .font(.system(size: 12))
                .foregroundStyle(Poolsuite.pal.inkMuted)
        }
    }
}

private struct RoutePicker: UIViewRepresentable {
    func makeUIView(context: Context) -> AVRoutePickerView {
        let view = AVRoutePickerView()
        view.activeTintColor = .label
        view.tintColor = .label
        return view
    }
    func updateUIView(_ uiView: AVRoutePickerView, context: Context) {}
}
