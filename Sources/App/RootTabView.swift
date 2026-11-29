import SwiftUI

struct RootTabView: View {
    @State private var homePath = NavigationPath()
    @State private var explorePath = NavigationPath()
    @State private var rankingsPath = NavigationPath()
    @State private var searchPath = NavigationPath()
    @State private var libraryPath = NavigationPath()

    var body: some View {
        TabView {
            NavigationStack(path: $homePath) {
                HomeView(
                    onMovieTap: { m in homePath.append(m) },
                    onSeeAll: { title, kind in
                        homePath.append(SeeAllRoute(title: title, kind: kind))
                    }
                )
                .navigationDestination(for: Movie.self) { m in
                    DetailView(slug: m.slug, fallbackName: m.name)
                }
                .navigationDestination(for: SeeAllRoute.self) { r in
                    SeeAllView(title: r.title, kind: r.kind) { m in
                        homePath.append(m)
                    }
                }
            }
            .tabItem { Label("Trang chủ", systemImage: "house.fill") }

            NavigationStack(path: $explorePath) {
                ExploreView { m in explorePath.append(m) }
                    .navigationDestination(for: Movie.self) { m in
                        DetailView(slug: m.slug, fallbackName: m.name)
                    }
            }
            .tabItem { Label("Khám phá", systemImage: "square.grid.2x2.fill") }

            NavigationStack(path: $rankingsPath) {
                RankingsView { m in rankingsPath.append(m) }
                    .navigationDestination(for: Movie.self) { m in
                        DetailView(slug: m.slug, fallbackName: m.name)
                    }
            }
            .tabItem { Label("Xếp hạng", systemImage: "chart.bar.fill") }

            NavigationStack(path: $searchPath) {
                SearchView { m in searchPath.append(m) }
                    .navigationDestination(for: Movie.self) { m in
                        DetailView(slug: m.slug, fallbackName: m.name)
                    }
            }
            .tabItem { Label("Tìm kiếm", systemImage: "magnifyingglass") }

            NavigationStack(path: $libraryPath) {
                LibraryView { item in
                    libraryPath.append(
                        LibraryDestination(slug: item.movieSlug, name: item.movieName)
                    )
                }
                .navigationDestination(for: LibraryDestination.self) { d in
                    DetailView(slug: d.slug, fallbackName: d.name)
                }
            }
            .tabItem { Label("Của tôi", systemImage: "person.crop.rectangle.stack.fill") }
        }
        .tint(Theme.accent)
        .onAppear {
            let a = UITabBarAppearance()
            a.configureWithOpaqueBackground()
            a.backgroundColor = UIColor(Theme.surface)
            UITabBar.appearance().standardAppearance = a
            if #available(iOS 15.0, *) {
                UITabBar.appearance().scrollEdgeAppearance = a
            }
        }
    }
}

struct SeeAllRoute: Hashable {
    let title: String
    let kind: HomeView.MovieSectionKind
}
