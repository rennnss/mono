import SwiftUI

struct NewsroomArticle: Identifiable {
    let id = UUID()
    let kicker: String
    let headline: String
    let dek: String
    let readTime: String
    let url: URL?
}

// Original sample copy written for this rebuild; links out to poolsuite.net.
private let sampleArticles: [NewsroomArticle] = [
    NewsroomArticle(
        kicker: "ON AIR",
        headline: "Poolsuite FM Is Broadcasting Live All Summer",
        dek: "The pool is open, the fader is up, and the good records never stop. Tune in daily from 9am sharp, whenever wherever phones is in range.",
        readTime: "3 min read",
        url: URL(string: "https://poolsuite.net")!
    ),
    NewsroomArticle(
        kicker: "MEMBERS",
        headline: "Exec Club Applications Are Open (Again)",
        dek: "Laminated cards, honorary titles, and the eternal quest for the perfect aperitivo pairing. Membership has its privileges.",
        readTime: "4 min read",
        url: URL(string: "https://poolsuite.net")!
    ),
    NewsroomArticle(
        kicker: "MIXTAPES",
        headline: "Six Mixtapes For Peak Pool Season",
        dek: "From Friday Nite Heat to Palm Court Jazz — the essential sides to flip when the sun is directly overhead and the cushions are warm.",
        readTime: "6 min read",
        url: URL(string: "https://poolsuite.net")!
    ),
    NewsroomArticle(
        kicker: "CULTURE",
        headline: "In Praise of the Two-Minute Track Intro",
        dek: "A defense of taking the scenic route to the drum break, one sun-warmed verse at a time.",
        readTime: "5 min read",
        url: URL(string: "https://poolsuite.net")!
    ),
    NewsroomArticle(
        kicker: "FIELD NOTES",
        headline: "Notes From a Poolside Listening Session",
        dek: "Sunscreen SPF 30, volume at a respectful 7, and forty-five uninterrupted minutes of Balearic gold.",
        readTime: "4 min read",
        url: URL(string: "https://poolsuite.net")!
    )
]

struct NewsroomScreen: View {
    var body: some View {
        ZStack {
            PaperBackground()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    ForEach(sampleArticles) { article in
                        articleCard(article)
                    }
                    Text("Stories link to poolsuite.net — the real newsroom of record.")
                        .font(Poolsuite.Fonts.mono(9))
                        .foregroundStyle(Poolsuite.Color.ink.opacity(0.5))
                        .padding(.top, 4)
                }
                .padding(16)
            }
        }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("NEWSROOM")
                .font(Poolsuite.Fonts.display(26))
                .tracking(3)
                .foregroundStyle(Poolsuite.Color.ink)
            Spacer()
            Text("THE PALM REPORT")
                .font(Poolsuite.Fonts.mono(10))
                .tracking(1.5)
                .foregroundStyle(Poolsuite.Color.ink.opacity(0.6))
        }
        .padding(.top, 12)
    }

    private func articleCard(_ article: NewsroomArticle) -> some View {
        Link(destination: article.url ?? URL(string: "https://poolsuite.net")!) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(article.kicker)
                        .font(Poolsuite.Fonts.mono(9))
                        .tracking(2)
                        .foregroundStyle(Poolsuite.Color.paper)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Poolsuite.Color.ink)
                        .clipShape(Capsule())
                    Spacer()
                    Text(article.readTime.uppercased())
                        .font(Poolsuite.Fonts.mono(9))
                        .foregroundStyle(Poolsuite.Color.ink.opacity(0.55))
                }
                Text(article.headline)
                    .font(Poolsuite.Fonts.body(19, weight: .heavy))
                    .foregroundStyle(Poolsuite.Color.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(article.dek)
                    .font(Poolsuite.Fonts.body(12, weight: .regular))
                    .foregroundStyle(Poolsuite.Color.ink.opacity(0.8))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 6) {
                    Text("READ THE STORY")
                        .font(Poolsuite.Fonts.mono(10))
                        .tracking(1.5)
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 10, weight: .bold))
                }
                .foregroundStyle(Poolsuite.Color.ink)
                .padding(.top, 2)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Poolsuite.Color.ink, lineWidth: 2.5))
            .shadow(color: Poolsuite.Color.ink, radius: 0, x: 4, y: 4)
        }
    }
}
