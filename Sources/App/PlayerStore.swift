import Foundation
import AVFoundation
import Combine

final class PlayerStore: ObservableObject {
    @Published var movie: MovieDetailInfo?
    @Published var servers: [ServerGroup] = []
    @Published var activeServerIndex: Int = 0
    @Published var activeEpisode: Episode?
    @Published var startTime: Double = 0

    var currentServer: ServerGroup? {
        guard servers.indices.contains(activeServerIndex) else { return nil }
        return servers[activeServerIndex]
    }

    var episodes: [Episode] { currentServer?.serverData ?? [] }

    var currentEpisodeIndex: Int? {
        guard let ep = activeEpisode else { return nil }
        return episodes.firstIndex(where: { $0.slug == ep.slug })
    }

    var hasNext: Bool {
        guard let i = currentEpisodeIndex else { return false }
        return i + 1 < episodes.count
    }

    var hasPrev: Bool {
        guard let i = currentEpisodeIndex else { return false }
        return i > 0
    }

    func open(movie: MovieDetailInfo, servers: [ServerGroup], episode: Episode, resumeAt: Double) {
        self.movie = movie
        self.servers = servers
        self.activeEpisode = episode
        self.startTime = resumeAt
        self.activeServerIndex = servers.firstIndex(where: { s in
            s.serverData.contains(where: { $0.slug == episode.slug })
        }) ?? 0
        configureAudioSession()
    }

    func switchServer(to index: Int) {
        guard servers.indices.contains(index), index != activeServerIndex else { return }
        let targetName = activeEpisode?.name
        activeServerIndex = index
        if let name = targetName,
           let same = servers[index].serverData.first(where: { $0.name == name }) {
            activeEpisode = same
        } else {
            activeEpisode = servers[index].serverData.first
        }
        startTime = 0
    }

    func nextEpisode() {
        guard let i = currentEpisodeIndex, i + 1 < episodes.count else { return }
        activeEpisode = episodes[i + 1]
        startTime = 0
    }

    func prevEpisode() {
        guard let i = currentEpisodeIndex, i > 0 else { return }
        activeEpisode = episodes[i - 1]
        startTime = 0
    }

    func selectEpisode(_ ep: Episode) {
        activeEpisode = ep
        startTime = 0
    }

    private func configureAudioSession() {
        let s = AVAudioSession.sharedInstance()
        try? s.setCategory(.playback, mode: .moviePlayback, options: [.allowAirPlay, .allowBluetooth])
        try? s.setActive(true)
    }
}
