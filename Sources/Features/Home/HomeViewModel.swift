import Foundation
import Combine

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var heroMovies: [Movie] = []
    @Published var latest: [Movie] = []
    @Published var seriesMovies: [Movie] = []
    @Published var singleMovies: [Movie] = []
    @Published var animationMovies: [Movie] = []
    @Published var isLoading = false
    @Published var errorMsg: String?

    private let api = APIClient.shared

    func load(force: Bool = false) async {
        if isLoading { return }
        if !force && !heroMovies.isEmpty { return }

        isLoading = true
        errorMsg = nil

        async let latestTask: MovieListEnvelope? = try? await api.latestMovies(page: 1)
        async let seriesTask: MovieListEnvelope? = try? await api.listByType(slug: "phim-bo", page: 1)
        async let singleTask: MovieListEnvelope? = try? await api.listByType(slug: "phim-le", page: 1)
        async let animTask: MovieListEnvelope? = try? await api.listByType(slug: "hoat-hinh", page: 1)

        let (l, s, si, a) = await (latestTask, seriesTask, singleTask, animTask)

        if let l = l { latest = l.items; heroMovies = Array(l.items.prefix(8)) }
        if let s = s { seriesMovies = s.items }
        if let si = si { singleMovies = si.items }
        if let a = a { animationMovies = a.items }

        if l == nil && s == nil && si == nil && a == nil {
            errorMsg = "Không tải được dữ liệu. Kiểm tra mạng."
        }
        isLoading = false
    }
}
