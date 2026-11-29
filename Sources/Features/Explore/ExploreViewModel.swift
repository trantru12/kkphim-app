import Foundation
import Combine

@MainActor
final class ExploreViewModel: ObservableObject {
    @Published var categories: [NamedRef] = []
    @Published var countries: [NamedRef] = []
    @Published var results: [Movie] = []
    @Published var isLoading = false
    @Published var isLoadingMore = false
    @Published var errorMsg: String?

    enum Filter: Hashable {
        case type(String, String)
        case category(NamedRef)
        case country(NamedRef)

        var title: String {
            switch self {
            case .type(let t, _):     return t
            case .category(let c):    return c.name
            case .country(let c):     return c.name
            }
        }
    }

    @Published var activeFilter: Filter? = nil
    @Published var currentPage = 1
    @Published var totalPages = 1

    private let api = APIClient.shared
    private var fetchTask: Task<Void, Never>?

    func loadFilters() async {
        async let c: [NamedRef]? = try? await api.categories()
        async let q: [NamedRef]? = try? await api.countries()
        let (cc, qq) = await (c, q)
        categories = cc ?? []
        countries = qq ?? []
    }

    func select(_ f: Filter) {
        activeFilter = f
        results = []
        currentPage = 1
        fetchTask?.cancel()
        fetchTask = Task { await fetch() }
    }

    func fetch() async {
        guard let f = activeFilter else { return }
        isLoading = true
        errorMsg = nil

        do {
            let env = try await request(for: f, page: 1)
            results = env.items
            totalPages = env.pagination?.totalPages ?? 1
            currentPage = 1
        } catch {
            errorMsg = "Không tải được. Thử lại."
        }
        isLoading = false
    }

    func loadMore() async {
        guard !isLoadingMore, currentPage < totalPages, let f = activeFilter else { return }
        isLoadingMore = true
        do {
            let next = currentPage + 1
            let env = try await request(for: f, page: next)
            results.append(contentsOf: env.items)
            currentPage = next
            totalPages = env.pagination?.totalPages ?? totalPages
        } catch {
            // silently ignore
        }
        isLoadingMore = false
    }

    private func request(for f: Filter, page: Int) async throws -> MovieListEnvelope {
        switch f {
        case .type(_, let slug):    return try await api.listByType(slug: slug, page: page)
        case .category(let c):      return try await api.listByCategory(slug: c.slug, page: page)
        case .country(let c):       return try await api.listByCountry(slug: c.slug, page: page)
        }
    }
}
