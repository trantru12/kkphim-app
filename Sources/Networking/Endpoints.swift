import Foundation

extension APIClient {
    func latestMovies(page: Int = 1) async throws -> MovieListEnvelope {
        try await get("danh-sach/phim-moi-cap-nhat", query: ["page": "\(page)"])
    }

    func listByCategory(slug: String, page: Int = 1) async throws -> MovieListEnvelope {
        try await get("v1/api/the-loai/\(slug)", query: ["page": "\(page)"])
    }

    func listByCountry(slug: String, page: Int = 1) async throws -> MovieListEnvelope {
        try await get("v1/api/quoc-gia/\(slug)", query: ["page": "\(page)"])
    }

    func listByType(slug: String, page: Int = 1) async throws -> MovieListEnvelope {
        try await get("v1/api/danh-sach/\(slug)", query: ["page": "\(page)"])
    }

    func search(keyword: String, page: Int = 1) async throws -> MovieListEnvelope {
        try await get("v1/api/tim-kiem", query: ["keyword": keyword, "page": "\(page)"])
    }

    func categories() async throws -> [NamedRef] {
        try await get("the-loai")
    }

    func countries() async throws -> [NamedRef] {
        try await get("quoc-gia")
    }

    func movieDetail(slug: String) async throws -> MovieDetail {
        try await get("phim/\(slug)")
    }
}
