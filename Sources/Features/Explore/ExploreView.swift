import SwiftUI

struct ExploreView: View {
    @StateObject private var vm = ExploreViewModel()
    let onMovieTap: (Movie) -> Void

    private let typeFilters: [ExploreViewModel.Filter] = [
        .type("Phim lẻ", "phim-le"),
        .type("Phim bộ", "phim-bo"),
        .type("Hoạt hình", "hoat-hinh"),
        .type("TV Shows", "tv-shows"),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if vm.activeFilter == nil {
                    filtersSection
                } else {
                    resultsSection
                }
            }
            .padding(.vertical, 12)
        }
        .background(Theme.bg.ignoresSafeArea())
        .task {
            await vm.loadFilters()
        }
    }

    private var filtersSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            chipRow(title: "Loại phim", filters: typeFilters)

            if !vm.categories.isEmpty {
                chipRow(title: "Thể loại",
                        filters: vm.categories.map { .category($0) })
            }

            if !vm.countries.isEmpty {
                chipRow(title: "Quốc gia",
                        filters: vm.countries.map { .country($0) })
            }
        }
    }

    private func chipRow(title: String, filters: [ExploreViewModel.Filter]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Theme.text)
                .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(filters.enumerated()), id: \.offset) { _, f in
                        Button { vm.select(f) } label: {
                            Text(f.title)
                                .font(.system(size: 13, weight: .medium))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(Theme.surface2)
                                .foregroundColor(Theme.text)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private var resultsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Button {
                    vm.activeFilter = nil
                    vm.results = []
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text(vm.activeFilter?.title ?? "")
                    }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Theme.accent)
                }
                Spacer()
            }
            .padding(.horizontal, 16)

            if vm.isLoading {
                loadingGrid
            } else if vm.results.isEmpty {
                emptyState
            } else {
                MovieGrid(
                    movies: vm.results,
                    onTap: onMovieTap,
                    onLoadMore: { _ in Task { await vm.loadMore() } }
                )
                if vm.isLoadingMore {
                    ProgressView().tint(Theme.accent).padding(.vertical, 12)
                }
            }
        }
    }

    private var loadingGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10),
                            GridItem(.flexible(), spacing: 10),
                            GridItem(.flexible(), spacing: 10)], spacing: 14) {
            ForEach(0..<12, id: \.self) { _ in MovieSkeletonCard() }
        }
        .padding(.horizontal, 12)
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "film")
                .font(.system(size: 34))
                .foregroundColor(Theme.textDim)
            Text("Không có phim nào")
                .foregroundColor(Theme.textDim)
        }
        .frame(maxWidth: .infinity)
        .padding(40)
    }
}
