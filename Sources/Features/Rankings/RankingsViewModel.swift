import Foundation
import Combine

@MainActor
final class RankingsViewModel: ObservableObject {
    enum Tab: String, CaseIterable {
        case series = "Phim bộ"
        case single = "Phim lẻ"
    }

    @Published var tab: Tab = .series
    @Published var seriesRanked: [Movie] = []
    @Published var singleRanked: [Movie] = []
    @Published var isLoading = false
    @Published var errorMsg: String?

    private let api = APIClient.shared
    private var loadedSeries = false
    private var loadedSingle = false

    var currentList: [Movie] {
        tab == .series ? seriesRanked : singleRanked
    }

    func loadIfNeeded() async {
        switch tab {
        case .series:
            guard !loadedSeries else { return }
            await loadSeries()
        case .single:
            guard !loadedSingle else { return }
            await loadSingle()
        }
    }

    func switchTab(_ t: Tab) async {
        guard t != tab else { return }
        tab = t
        await loadIfNeeded()
    }

    private func loadSeries() async {
        isLoading = true; errorMsg = nil
        do {
            let env = try await api.listByType(slug: "phim-bo", page: 1)
            seriesRanked = Self.rank(env.items)
            loadedSeries = true
        } catch {
            errorMsg = "Không tải được. Thử lại."
        }
        isLoading = false
    }

    private func loadSingle() async {
        isLoading = true; errorMsg = nil
        do {
            let env = try await api.listByType(slug: "phim-le", page: 1)
            singleRanked = Self.rank(env.items)
            loadedSingle = true
        } catch {
            errorMsg = "Không tải được. Thử lại."
        }
        isLoading = false
    }

    private static func rank(_ items: [Movie]) -> [Movie] {
        items.sorted { a, b in
            let ay = a.year ?? 0
            let by = b.year ?? 0
            if ay != by { return ay > by }
            let am = a.modified ?? ""
            let bm = b.modified ?? ""
            return am > bm
        }
    }
}
