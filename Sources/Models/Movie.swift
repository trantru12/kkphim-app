import Foundation

struct Movie: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let slug: String
    let originName: String?
    let posterURL: String?
    let thumbURL: String?
    let year: Int?
    let modified: String?
    let episodeCurrent: String?
    let quality: String?
    let lang: String?
    let time: String?
    let content: String?

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case name, slug, year, modified, quality, lang, time, content
        case originName     = "origin_name"
        case posterURL      = "poster_url"
        case thumbURL       = "thumb_url"
        case episodeCurrent = "episode_current"
    }
}

extension Movie {
    var posterFullURL: URL? {
        guard let p = posterURL, !p.isEmpty else { return thumbFullURL }
        return Self.absolutize(p)
    }
    
    var thumbFullURL: URL? {
        if let t = thumbURL, !t.isEmpty { return Self.absolutize(t) }
        return Self.absolutize(posterURL ?? "")
    }
    
    private static func absolutize(_ s: String) -> URL? {
        if s.hasPrefix("http") { return URL(string: s) }
        return URL(string: "https://phimimg.com/\(s.trimmingCharacters(in: CharacterSet(charactersIn: "/")))")
    }
    
    var cleanEpisodeText: String {
        (episodeCurrent ?? "").trimmingCharacters(in: .whitespaces)
    }
}
