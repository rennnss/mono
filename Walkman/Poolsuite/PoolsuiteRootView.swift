import SwiftUI

/// Root container (spec §4): 3 folder-tabs, per-screen top bar,
/// splash on cold launch, theme skin from Settings.
struct PoolsuiteRootView: View {
    @StateObject private var viewModel = WalkmanViewModel()
    @State private var tab: PoolsuiteTab = .player
    @State private var showSplash = true
    @AppStorage("poolsuite.skin") private var skinRaw = PoolsuiteSkin.cream.rawValue
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Poolsuite.skin = PoolsuiteSkin(rawValue: skinRaw) ?? .cream
        return ZStack {
            Group {
                ZStack {
                    Group {
                        switch tab {
                        case .player:   PlayerScreen().environmentObject(viewModel)
                        case .mixtapes: MixtapesScreen().environmentObject(viewModel)
                        case .newsroom: NewsroomScreen()
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    VStack(spacing: 0) {
                        Spacer()
                        PoolsuiteTabBar(selection: $tab)
                    }
                    .ignoresSafeArea(edges: .bottom)
                }
                .id(skinRaw) // re-render themed subtree on skin swap
            }

            if showSplash {
                SplashView()
                    .transition(.opacity)
                    .zIndex(100)
            }
        }
        .preferredColorScheme(skinRaw == "night" ? .dark : .light)
        .onAppear {
            let delay = reduceMotion ? 0.15 : 1.6
            withAnimation(.easeInOut(duration: 0.35).delay(delay)) {
                showSplash = false
            }
        }
    }
}