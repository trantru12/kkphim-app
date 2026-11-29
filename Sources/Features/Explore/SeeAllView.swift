import SwiftUI

struct SeeAllView: View {
    let title: String
    let kind: HomeView.MovieSectionKind
    let onMovieTap: (Movie) -> Void

    @State private var items: [Movie] = []
    @State private var page = 1
    @State private var totalPages = 1
    @State private var isLoading = false
    @State private var isLoadingMore = false

    private let api = APIClient.shared

    var body: some View {
        ScrollView {
            if isLoading && items.isEmpty {
                loadingGrid
            } else {
                MovieGrid(
                    movies: items,
                    onTap: onMovieTap,
                    onLoadMore: { _ in Task { await loadMore() } }
                )
                if isLoadingMore {
                    ProgressView().tint(Theme.accent).padding(.vertical, 12)
                }
            }
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .task { await load() }
    }

    private var loadingGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10),
                            GridItem(.flexible(), spacing: 10),
                            GridItem(.flexible(), spacing: 10)], spacing: 14) {
            ForEach(0..<12, id: \.self) { _ in MovieSkeletonCard() }
        }
        .padding(12)
    }

    private func load() async {
        guard items.isEmpty else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let env = try await fetch(page: 1)
            items = env.items
            totalPages = env.pagination?.totalPages ?? 1
            page = 1
        } catch { }
    }

    private func loadMore() async {
        guard !isLoadingMore, page < totalPages else { return }
        isLoadingMore = true
        defer { isLoadingMore = false }
        do {
            let next = page + 1
            let env = try await fetch(page: next)
            items.append(contentsOf: env.items)
            page = next
            totalPages = env.pagination?.totalPages ?? totalPages
        } catch { }
    }

    private func fetch(page: Int) async throws -> MovieListEnvelope {
        switch kind {
        case .latest:    return try await api.latestMovies(page: page)
        case .series:    return try await api.listByType(slug: "phim-bo", page: page)
        case .single:    return try await api.listByType(slug: "phim-le", page: page)
        case .animation: return try await api.listByType(slug: "hoat-hinh", page: page)
        }
    }
}
