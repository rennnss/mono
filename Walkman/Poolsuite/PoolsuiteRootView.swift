import SwiftUI

/// Root container for the Poolsuite-style rebuild.
/// Keeps the existing WalkmanViewModel (local library playback) and layers
/// the poolside-radio experience on top.
struct PoolsuiteRootView: View {
    @StateObject private var viewModel = WalkmanViewModel()
    @State private var tab: Tab = .player

    enum Tab: Int, CaseIterable {
        case player, mixtapes, newsroom, member

        var title: String {
            switch self {
            case .player: return "PLAYER"
            case .mixtapes: return "MIXTAPES"
            case .newsroom: return "NEWSROOM"
            case .member: return "MEMBER"
            }
        }

        var icon: String {
            switch self {
            case .player: return "dot.radiowaves.left.and.right"
            case .mixtapes: return "recordingtape"
            case .newsroom: return "newspaper.fill"
            case .member: return "person.crop.square.filled"
            }
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch tab {
                case .player: PlayerScreen().environmentObject(viewModel)
                case .mixtapes: MixtapesScreen()
                case .newsroom: NewsroomScreen()
                case .member: MemberCardScreen()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea(edges: .bottom)

            tabBar
        }
        .preferredColorScheme(.light)
    }

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(Tab.allCases, id: \.self) { item in
                Button {
                    withAnimation(.snappy(duration: 0.2)) { tab = item }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: item.icon)
                            .font(.system(size: 19, weight: .bold))
                        Text(item.title)
                            .font(Poolsuite.Fonts.mono(9))
                            .tracking(1.5)
                    }
                    .foregroundStyle(tab == item ? Poolsuite.Color.ink : Poolsuite.Color.ink.opacity(0.45))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(tab == item ? Poolsuite.Color.cream : Color.clear)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(item.title)
            }
        }
        .background(
            Poolsuite.Color.paper
                .overlay(Rectangle().fill(Poolsuite.Color.ink).frame(height: 2.5), alignment: .top)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}
