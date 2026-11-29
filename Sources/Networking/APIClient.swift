import Foundation

enum APIError: Error, LocalizedError {
    case badStatus(Int)
    case decode(Error)
    case badURL

    var errorDescription: String? {
        switch self {
        case .badStatus(let c): return "HTTP \(c)"
        case .decode(let e):    return "Decode: \(e.localizedDescription)"
        case .badURL:           return "URL không hợp lệ"
        }
    }
}

final class APIClient {
    static let shared = APIClient()
    private let base = URL(string: "https://phimapi.com")!
    private let session: URLSession = {
        let c = URLSessionConfiguration.default
        c.timeoutIntervalForRequest = 20
        c.requestCachePolicy = .reloadIgnoringLocalCacheData
        c.httpAdditionalHeaders = [
            "User-Agent": "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1"
        ]
        return URLSession(configuration: c)
    }()
    private let decoder = JSONDecoder()

    func get<T: Decodable>(_ path: String, query: [String: String] = [:]) async throws -> T {
        guard var comps = URLComponents(
            url: base.appendingPathComponent(path),
            resolvingAgainstBaseURL: false
        ) else { throw APIError.badURL }

        if !query.isEmpty {
            comps.queryItems = query.map { URLQueryItem(name: $0.key, value: $0.value) }
        }
        guard let url = comps.url else { throw APIError.badURL }

        let (data, resp) = try await session.data(from: url)
        guard let http = resp as? HTTPURLResponse else { throw APIError.badStatus(-1) }
        guard (200..<300).contains(http.statusCode) else { throw APIError.badStatus(http.statusCode) }

        do { return try decoder.decode(T.self, from: data) }
        catch { throw APIError.decode(error) }
    }
}
