import SwiftUI

struct SectionRow: View {
    let title: String
    let movies: [Movie]
    var isLoading: Bool = false
    let onSeeAll: (() -> Void)?
    let onTap: (Movie) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Theme.text)
                Spacer()
                if let onSeeAll {
                    Button(action: onSeeAll) {
                        HStack(spacing: 2) {
                            Text("Xem tất cả").font(.system(size: 13))
                            Image(systemName: "chevron.right").font(.system(size: 10, weight: .semibold))
                        }
                        .foregroundColor(Theme.accent)
                    }
                }
            }
            .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    if isLoading {
                        ForEach(0..<4, id: \.self) { _ in MovieSkeletonCard() }
                    } else {
                        ForEach(movies) { m in
                            Button { onTap(m) } label: { MovieCard(movie: m) }
                                .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }
}

struct MovieGrid: View {
    let movies: [Movie]
    var isLoadingMore: Bool = false
    let onTap: (Movie) -> Void
    let onLoadMore: (Movie) -> Void

    private let cols = [GridItem(.flexible(), spacing: 10),
                        GridItem(.flexible(), spacing: 10),
                        GridItem(.flexible(), spacing: 10)]

    var body: some View {
        LazyVGrid(columns: cols, spacing: 14) {
            ForEach(movies) { m in
                Button { onTap(m) } label: {
                    MovieCard(movie: m, width: .infinity)
                }
                .buttonStyle(.plain)
                .onAppear {
                    if m.id == movies.last?.id { onLoadMore(m) }
                }
            }
        }
        .padding(.horizontal, 12)
    }
}
