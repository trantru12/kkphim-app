import Foundation

struct Pagination: Codable {
    let totalItems: Int?
    let totalItemsPerPage: Int?
    let currentPage: Int?
    let totalPages: Int?
}

struct MovieListEnvelope: Codable {
    let items: [Movie]
    let pagination: Pagination?

    enum RootKeys: String, CodingKey { case items, pagination, data }
    enum DataKeys: String, CodingKey { case items, params, pagination }
    enum ParamsKeys: String, CodingKey { case pagination }

    init(from decoder: Decoder) throws {
        let root = try decoder.container(keyedBy: RootKeys.self)

        // Shape 1: items directly at root
        if let direct = try? root.decode([Movie].self, forKey: .items) {
            self.items = direct
            self.pagination = try? root.decode(Pagination.self, forKey: .pagination)
            return
        }

        // Shape 2: nested inside "data"
        let data = try root.nestedContainer(keyedBy: DataKeys.self, forKey: .data)
        self.items = (try? data.decode([Movie].self, forKey: .items)) ?? []
        
        if let p = try? data.decode(Pagination.self, forKey: .pagination) {
            self.pagination = p
        } else if let params = try? data.nestedContainer(keyedBy: ParamsKeys.self, forKey: .params),
                  let p = try? params.decode(Pagination.self, forKey: .pagination) {
            self.pagination = p
        } else {
            self.pagination = nil
        }
    }
}
