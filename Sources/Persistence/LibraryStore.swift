import Foundation
import Combine

enum LibraryType: String, Codable, CaseIterable {
    case watching
    case watched
    case watchLater
    case favorite

    var label: String {
        switch self {
        case .watching:   return "Đang xem"
        case .watched:    return "Đã xem"
        case .watchLater: return "Xem sau"
        case .favorite:   return "Yêu thích"
        }
    }
}

struct WatchProgress: Codable, Hashable {
    var episodeSlug: String
    var episodeName: String
    var currentTime: Double
    var duration: Double
    var lastWatched: Date
    var completed: Bool { duration > 0 && currentTime / duration >= 0.9 }
}

struct LibraryItem: Codable, Identifiable, Hashable {
    var id: String { "\(movieSlug)__\(type.rawValue)" }
    let movieSlug: String
    let movieName: String
    let posterURL: String?
    let type: LibraryType
    var addedDate: Date
    var progress: WatchProgress?

    static func == (l: LibraryItem, r: LibraryItem) -> Bool { l.id == r.id }
    func hash(into h: inout Hasher) { h.combine(id) }
}

final class LibraryStore: ObservableObject {
    @Published private(set) var items: [LibraryItem] = []
    private let fileURL: URL
    private let queue = DispatchQueue(label: "lib.store", qos: .utility)

    init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        fileURL = docs.appendingPathComponent("kkphim_library.json")
        load()
    }

    // MARK: - Queries
    func items(of type: LibraryType) -> [LibraryItem] {
        items.filter { $0.type == type }
            .sorted { $0.addedDate > $1.addedDate }
    }

    func contains(slug: String, type: LibraryType) -> Bool {
        items.contains { $0.movieSlug == slug && $0.type == type }
    }

    func progress(for movieSlug: String) -> WatchProgress? {
        items.first { $0.movieSlug == movieSlug && $0.type == .watching }?.progress
    }

    // MARK: - Mutations
    func toggle(movie: Movie, type: LibraryType) {
        let s = movie.slug
        if let idx = items.firstIndex(where: { $0.movieSlug == s && $0.type == type }) {
            items.remove(at: idx)
        } else {
            items.append(LibraryItem(
                movieSlug: s,
                movieName: movie.name,
                posterURL: movie.posterFullURL?.absoluteString,
                type: type,
                addedDate: Date(),
                progress: nil
            ))
        }
        save()
    }

    func add(movie: Movie, type: LibraryType) {
        guard !contains(slug: movie.slug, type: type) else { return }
        items.append(LibraryItem(
            movieSlug: movie.slug,
            movieName: movie.name,
            posterURL: movie.posterFullURL?.absoluteString,
            type: type,
            addedDate: Date(),
            progress: nil
        ))
        save()
    }

    func remove(id: String) {
        items.removeAll { $0.id == id }
        save()
    }

    func updateProgress(
        movie: Movie,
        episode: Episode,
        currentTime: Double,
        duration: Double
    ) {
        guard duration > 0 else { return }
        let prog = WatchProgress(
            episodeSlug: episode.slug,
            episodeName: episode.name,
            currentTime: currentTime,
            duration: duration,
            lastWatched: Date()
        )

        if let idx = items.firstIndex(where: { $0.movieSlug == movie.slug && $0.type == .watching }) {
            items[idx].progress = prog
            items[idx].addedDate = Date()
        } else {
            items.append(LibraryItem(
                movieSlug: movie.slug,
                movieName: movie.name,
                posterURL: movie.posterFullURL?.absoluteString,
                type: .watching,
                addedDate: Date(),
                progress: prog
            ))
        }

        if prog.completed,
           !contains(slug: movie.slug, type: .watched) {
            add(movie: movie, type: .watched)
        }

        save()
    }

    // MARK: - Disk
    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        items = (try? JSONDecoder().decode([LibraryItem].self, from: data)) ?? []
    }

    private func save() {
        let snapshot = items
        let url = fileURL
        queue.async {
            guard let data = try? JSONEncoder().encode(snapshot) else { return }
            try? data.write(to: url, options: .atomic)
        }
    }
}
