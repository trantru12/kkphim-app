import Foundation
import Combine

@MainActor
final class SearchViewModel: ObservableObject {
    @Published var keyword: String = ""
    @Published var results: [Movie] = []
    @Published var isLoading = false
    @Published var isLoadingMore = false
    @Published var errorMsg: String?

    private let api = APIClient.shared
    private var page = 1
    private var totalPages = 1
    private var debounceTask: Task<Void, Never>?
    private var lastQuery = ""

    var hasQuery: Bool { !lastQuery.isEmpty }

    func onKeywordChange(_ new: String) {
        debounceTask?.cancel()
        guard !new.trimmingCharacters(in: .whitespaces).isEmpty else {
            results = []
            lastQuery = ""
            errorMsg = nil
            return
        }
        debounceTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 350_000_000)
            guard !Task.isCancelled else { return }
            await self?.performSearch(new)
        }
    }

    func searchNow(_ term: String) async {
        keyword = term
        await performSearch(term)
    }

    private func performSearch(_ term: String) async {
        let t = term.trimmingCharacters(in: .whitespaces)
        guard !t.isEmpty else { return }
        lastQuery = t
        isLoading = true
        errorMsg = nil
        do {
            let env = try await api.search(keyword: t, page: 1)
            results = env.items
            page = 1
            totalPages = env.pagination?.totalPages ?? 1
        } catch {
            errorMsg = "Không tìm được. Thử lại."
            results = []
        }
        isLoading = false
    }

    func loadMore() async {
        guard !isLoadingMore, !lastQuery.isEmpty, page < totalPages else { return }
        isLoadingMore = true
        defer { isLoadingMore = false }
        do {
            let next = page + 1
            let env = try await api.search(keyword: lastQuery, page: next)
            results.append(contentsOf: env.items)
            page = next
            totalPages = env.pagination?.totalPages ?? totalPages
        } catch { }
    }
}
