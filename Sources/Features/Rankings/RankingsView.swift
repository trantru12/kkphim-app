import SwiftUI
import SDWebImageSwiftUI

struct RankingsView: View {
    @StateObject private var vm = RankingsViewModel()
    let onMovieTap: (Movie) -> Void

    var body: some View {
        VStack(spacing: 0) {
            segmented

            ScrollView {
                if vm.isLoading && vm.currentList.isEmpty {
                    loadingList
                } else if let err = vm.errorMsg, vm.currentList.isEmpty {
                    errorView(err)
                } else if vm.currentList.isEmpty {
                    emptyView
                } else {
                    LazyVStack(spacing: 10) {
                        ForEach(Array(vm.currentList.enumerated()), id: \.element.id) { idx, m in
                            Button { onMovieTap(m) } label: {
                                RankRow(rank: idx + 1, movie: m)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
            }
        }
        .background(Theme.bg.ignoresSafeArea())
        .task { await vm.loadIfNeeded() }
    }

    private var segmented: some View {
        HStack(spacing: 0) {
            ForEach(RankingsViewModel.Tab.allCases, id: \.self) { t in
                Button {
                    Task { await vm.switchTab(t) }
                } label: {
                    VStack(spacing: 6) {
                        Text(t.rawValue)
                            .font(.system(size: 14, weight: vm.tab == t ? .semibold : .regular))
                            .foregroundColor(vm.tab == t ? Theme.text : Theme.textDim)
                        Rectangle()
                            .fill(vm.tab == t ? Theme.accent : Color.clear)
                            .frame(height: 2)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 40)
        .background(Theme.bg)
    }

    private var loadingList: some View {
        VStack(spacing: 10) {
            ForEach(0..<8, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 10)
                    .fill(Theme.surface2)
                    .frame(height: 100)
                    .shimmering()
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
    }

    private func errorView(_ msg: String) -> some View {
        VStack(spacing: 10) {
            Image(systemName: "wifi.exclamationmark").font(.system(size: 34))
                .foregroundColor(Theme.textDim)
            Text(msg).foregroundColor(Theme.textDim)
            Button("Thử lại") {
                Task { await vm.loadIfNeeded() }
            }.foregroundColor(Theme.accent)
        }
        .padding(40)
    }

    private var emptyView: some View {
        VStack(spacing: 8) {
            Image(systemName: "chart.bar").font(.system(size: 34))
                .foregroundColor(Theme.textDim)
            Text("Chưa có dữ liệu").foregroundColor(Theme.textDim)
        }
        .padding(40)
    }
}

private struct RankRow: View {
    let rank: Int
    let movie: Movie

    var body: some View {
        HStack(spacing: 12) {
            Text("\(rank)")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(rankColor)
                .frame(width: 32)

            WebImage(url: movie.posterFullURL)
                .resizable()
                .indicator(.activity)
                .scaledToFill()
                .frame(width: 64, height: 92)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(movie.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Theme.text)
                    .lineLimit(2)

                if let o = movie.originName, !o.isEmpty {
                    Text(o)
                        .font(.system(size: 11))
                        .foregroundColor(Theme.textDim)
                        .lineLimit(1)
                }

                HStack(spacing: 8) {
                    if let y = movie.year {
                        Text("\(String(y))").font(.system(size: 11))
                    }
                    if let q = movie.quality, !q.isEmpty {
                        Text(q).font(.system(size: 11, weight: .semibold))
                            .foregroundColor(Theme.gold)
                    }
                    if !movie.cleanEpisodeText.isEmpty {
                        Text(movie.cleanEpisodeText).font(.system(size: 11))
                    }
                }
                .foregroundColor(Theme.textDim)
            }
            Spacer()
        }
        .padding(10)
        .kkCard()
    }

    private var rankColor: Color {
        switch rank {
        case 1: return Theme.gold
        case 2: return Color(white: 0.78)
        case 3: return Color(red: 0.80, green: 0.50, blue: 0.25)
        default: return Theme.textDim
        }
    }
}
