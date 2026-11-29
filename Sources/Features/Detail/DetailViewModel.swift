import Foundation
import Combine

@MainActor
final class DetailViewModel: ObservableObject {
    @Published var detail: MovieDetail?
    @Published var isLoading = false
    @Published var errorMsg: String?
    @Published var activeServerIndex = 0

    private let api = APIClient.shared

    var info: MovieDetailInfo? { detail?.movie }
    var servers: [ServerGroup] { detail?.episodes ?? [] }
    var activeServer: ServerGroup? {
        guard let s = detail?.episodes, s.indices.contains(activeServerIndex) else { return nil }
        return s[activeServerIndex]
    }
    var episodes: [Episode] { activeServer?.serverData ?? [] }

    func load(slug: String) async {
        guard detail == nil else { return }
        isLoading = true
        errorMsg = nil
        do {
            let d = try await api.movieDetail(slug: slug)
            let firstValid = d.episodes.firstIndex(where: { !$0.serverData.isEmpty }) ?? 0
            self.detail = d
            self.activeServerIndex = firstValid
        } catch {
            errorMsg = "Không tải được chi tiết phim."
        }
        isLoading = false
    }

    func retry(slug: String) async {
        detail = nil
        await load(slug: slug)
    }

    func setServer(_ idx: Int) {
        guard idx != activeServerIndex else { return }
        activeServerIndex = idx
    }
}
