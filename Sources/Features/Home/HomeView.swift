import SwiftUI

struct HomeView: View {
    @StateObject private var vm = HomeViewModel()
    let onMovieTap: (Movie) -> Void
    let onSeeAll: (String, MovieSectionKind) -> Void

    enum MovieSectionKind {
        case latest, series, single, animation
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                if vm.isLoading && vm.latest.isEmpty {
                    skeletonHome
                } else if let err = vm.errorMsg, vm.latest.isEmpty {
                    errorView(err)
                } else {
                    if !vm.heroMovies.isEmpty {
                        HeroCarousel(movies: vm.heroMovies, onTap: onMovieTap)
                            .padding(.top, 4)
                    }

                    SectionRow(
                        title: "Mới cập nhật",
                        movies: vm.latest,
                        isLoading: vm.isLoading,
                        onSeeAll: { onSeeAll("Phim mới", .latest) },
                        onTap: onMovieTap
                    )

                    SectionRow(
                        title: "Phim bộ",
                        movies: vm.seriesMovies,
                        isLoading: vm.isLoading,
                        onSeeAll: { onSeeAll("Phim bộ", .series) },
                        onTap: onMovieTap
                    )

                    SectionRow(
                        title: "Phim lẻ",
                        movies: vm.singleMovies,
                        isLoading: vm.isLoading,
                        onSeeAll: { onSeeAll("Phim lẻ", .single) },
                        onTap: onMovieTap
                    )

                    SectionRow(
                        title: "Hoạt hình",
                        movies: vm.animationMovies,
                        isLoading: vm.isLoading,
                        onSeeAll: { onSeeAll("Hoạt hình", .animation) },
                        onTap: onMovieTap
                    )

                    Spacer(minLength: 20)
                }
            }
        }
        .background(Theme.bg.ignoresSafeArea())
        .refreshable { await vm.load(force: true) }
        .task { await vm.load() }
    }

    private var skeletonHome: some View {
        VStack(spacing: 20) {
            RoundedRectangle(cornerRadius: 0)
                .fill(Theme.surface2)
                .frame(height: 220)
                .shimmering()
            ForEach(0..<3, id: \.self) { _ in
                SectionRow(title: "Đang tải", movies: [], isLoading: true, onSeeAll: nil, onTap: { _ in })
            }
        }
    }

    private func errorView(_ msg: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 40))
                .foregroundColor(Theme.textDim)
            Text(msg)
                .foregroundColor(Theme.textDim)
                .multilineTextAlignment(.center)
            Button("Thử lại") {
                Task { await vm.load(force: true) }
            }
            .foregroundColor(Theme.accent)
        }
        .padding(40)
    }
}
