import Foundation

struct MovieDetail: Codable {
    let movie: MovieDetailInfo
    let episodes: [ServerGroup]
}

struct MovieDetailInfo: Codable {
    let id: String
    let name: String
    let slug: String
    let originName: String?
    let posterURL: String?
    let thumbURL: String?
    let year: Int?
    let content: String?
    let status: String?
    let time: String?
    let quality: String?
    let lang: String?
    let episodeCurrent: String?
    let episodeTotal: String?
    let categories: [NamedRef]?
    let countries: [NamedRef]?
    let actor: [String]?

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case name, slug, year, content, status, time, quality, lang, actor
        case originName     = "origin_name"
        case posterURL      = "poster_url"
        case thumbURL       = "thumb_url"
        case episodeCurrent = "episode_current"
        case episodeTotal   = "episode_total"
        case categories     = "category"
        case countries      = "country"
    }
}

struct NamedRef: Codable, Hashable {
    let id: String?
    let name: String
    let slug: String

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case name, slug
    }
}

struct ServerGroup: Codable, Hashable {
    let serverName: String
    let serverData: [Episode]

    enum CodingKeys: String, CodingKey {
        case serverName = "server_name"
        case serverData = "server_data"
    }
}

struct Episode: Codable, Hashable {
    let name: String
    let slug: String
    let filename: String?
    let linkEmbed: String?
    let linkM3U8: String?

    enum CodingKeys: String, CodingKey {
        case name, slug, filename
        case linkEmbed = "link_embed"
        case linkM3U8  = "link_m3u8"
    }
}
