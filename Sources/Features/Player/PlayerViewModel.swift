import Foundation
import Combine
import AVFoundation

@MainActor
final class PlayerViewModel: ObservableObject {
    @Published var currentTime: Double = 0
    @Published var duration: Double = 0
    @Published var isPlaying: Bool = false
    @Published var isBuffering: Bool = false
    @Published var errorMsg: String?

    @Published var playbackRate: Float = 1.0
    @Published var showControls = true
    @Published var controlsOpacity: Double = 1.0

    var player: AVPlayer?
    private var timeObserver: Any?
    private var itemStatusObserver: NSKeyValueObservation?
    private var timeControlObserver: NSKeyValueObservation?
    private var progressTimer: Timer?
    private var hideControlsTask: Task<Void, Never>?

    private weak var library: LibraryStore?
    private weak var playerStore: PlayerStore?

    func bind(store: PlayerStore, library: LibraryStore) {
        self.playerStore = store
        self.library = library
    }

    // MARK: - Load
    func load(url: URL, startTime: Double) {
        destroyPlayer()

        let asset = AVURLAsset(url: url, options: [
            "AVURLAssetHTTPHeaderFieldsKey": [
                "User-Agent": "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1",
                "Referer": "https://kkphim.com/"
            ]
        ])
        let item = AVPlayerItem(asset: asset)
        let p = AVPlayer(playerItem: item)
        p.automaticallyWaitsToMinimizeStalling = true
        self.player = p

        itemStatusObserver = item.observe(\.status, options: [.new, .initial]) { [weak self] item, _ in
            Task { @MainActor in
                switch item.status {
                case .readyToPlay:
                    self?.isBuffering = false
                    if let d = item.duration.seconds as Double?, d.isFinite, d > 0 {
                        self?.duration = d
                    }
                    if startTime > 0 {
                        self?.seek(to: startTime)
                    }
                    p.play()
                    self?.isPlaying = true
                case .failed:
                    self?.errorMsg = item.error?.localizedDescription ?? "Lỗi phát video."
                    self?.isBuffering = false
                default:
                    self?.isBuffering = true
                }
            }
        }

        timeControlObserver = p.observe(\.timeControlStatus, options: [.new]) { [weak self] player, _ in
            Task { @MainActor in
                self?.isPlaying = (player.timeControlStatus == .playing)
                self?.isBuffering = (player.timeControlStatus == .waitingToPlayAtSpecifiedRate)
            }
        }

        timeObserver = p.addPeriodicTimeObserver(
            forInterval: CMTime(seconds: 0.5, preferredTimescale: 600),
            queue: .main
        ) { [weak self] time in
            Task { @MainActor in
                guard let self else { return }
                self.currentTime = time.seconds
                if let d = self.player?.currentItem?.duration.seconds, d.isFinite, d > 0 {
                    self.duration = d
                }
            }
        }
    }

    func destroyPlayer() {
        if let t = timeObserver, let p = player {
            p.removeTimeObserver(t)
        }
        timeObserver = nil
        itemStatusObserver?.invalidate(); itemStatusObserver = nil
        timeControlObserver?.invalidate(); timeControlObserver = nil
        player?.pause()
        player = nil
    }

    // MARK: - Playback
    func togglePlayPause() {
        guard let p = player else { return }
        if isPlaying {
            p.pause()
        } else {
            p.play()
        }
        scheduleHide()
    }

    func seek(to seconds: Double) {
        guard let p = player else { return }
        let time = CMTime(seconds: seconds, preferredTimescale: 600)
        p.seek(to: time, toleranceBefore: .zero, toleranceAfter: .zero)
        currentTime = seconds
    }

    func skip(_ delta: Int) {
        let target = max(0, min(duration, currentTime + Double(delta)))
        seek(to: target)
    }

    func setRate(_ rate: Float) {
        playbackRate = rate
        player?.rate = rate
        if !isPlaying { player?.pause() }
    }

    // MARK: - Controls visibility
    func toggleControls() {
        withAnimation(.easeInOut(duration: 0.2)) {
            showControls.toggle()
            controlsOpacity = showControls ? 1 : 0
        }
        if showControls { scheduleHide() }
    }

    func scheduleHide() {
        hideControlsTask?.cancel()
        hideControlsTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            guard !Task.isCancelled else { return }
            await MainActor.run {
                withAnimation(.easeInOut(duration: 0.25)) {
                    self?.showControls = false
                    self?.controlsOpacity = 0
                }
            }
        }
    }

    // MARK: - Progress persistence
    func startProgressTracking() {
        stopProgressTracking()
        progressTimer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.persistProgress() }
        }
    }

    func stopProgressTracking() {
        progressTimer?.invalidate()
        progressTimer = nil
        persistProgress()
    }

    func persistProgress() {
        guard let store = playerStore,
              let lib = library,
              let movie = store.movie,
              let ep = store.activeEpisode,
              currentTime > 5,
              duration > 0 else { return }

        let movieModel = Movie(
            id: movie.id, name: movie.name, slug: movie.slug,
            originName: movie.originName, posterURL: movie.posterURL,
            thumbURL: movie.thumbURL, year: movie.year,
            modified: nil, episodeCurrent: movie.episodeCurrent,
            quality: movie.quality, lang: movie.lang, time: movie.time,
            content: movie.content
        )
        lib.updateProgress(movie: movieModel, episode: ep,
                           currentTime: currentTime, duration: duration)
    }
}
