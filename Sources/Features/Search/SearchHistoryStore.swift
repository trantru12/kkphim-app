import Foundation
import Combine

final class SearchHistoryStore: ObservableObject {
    @Published private(set) var terms: [String] = []
    private let key = "kkphim.searchHistory"
    private let maxCount = 30

    init() { load() }

    func add(_ term: String) {
        let t = term.trimmingCharacters(in: .whitespaces)
        guard !t.isEmpty else { return }
        terms.removeAll { $0.caseInsensitiveCompare(t) == .orderedSame }
        terms.insert(t, at: 0)
        if terms.count > maxCount { terms = Array(terms.prefix(maxCount)) }
        persist()
    }

    func remove(_ term: String) {
        terms.removeAll { $0 == term }
        persist()
    }

    func clear() {
        terms.removeAll()
        persist()
    }

    private func load() {
        terms = UserDefaults.standard.stringArray(forKey: key) ?? []
    }

    private func persist() {
        UserDefaults.standard.set(terms, forKey: key)
    }
}
