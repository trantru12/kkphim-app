import SwiftUI
import AVFoundation

struct PlayerScreen: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var playerStore: PlayerStore
    @EnvironmentObject private var library: LibraryStore

    @StateObject private var vm = PlayerViewModel()

    @State private var showEpisodeSheet = false
    @State private var showSpeedMenu = false
    @State private var showServerMenu = false
    @State private var didLoad = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black.ignoresSafeArea()

                if let p = vm.player {
                    VideoPlayerView(player: p)
                        .ignoresSafeArea()
                }

                if let msg = vm.errorMsg {
                    errorOverlay(msg)
                }

                controlsLayer(geo: geo)
                    .opacity(vm.controlsOpacity)
                    .allowsHitTesting(vm.showControls)
            }
        }
        .preferredColorScheme(.dark)
        .statusBar(hidden: true)
        .onAppear {
            vm.bind(store: playerStore, library: library)
            vm.startProgressTracking()
            vm.scheduleHide()
            UIApplication.shared.isIdleTimerDisabled = true
            loadCurrentStream()
        }
        .onDisappear {
            vm.stopProgressTracking()
            vm.destroyPlayer()
            UIApplication.shared.isIdleTimerDisabled = false
            UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
        }
        .onChange(of: playerStore.activeEpisode?.slug) { _ in
            loadCurrentStream()
        }
        .sheet(isPresented: $showEpisodeSheet) {
            episodeSheet.presentationDetents([.medium, .large])
        }
        .confirmationDialog("Tốc độ phát", isPresented: $showSpeedMenu, titleVisibility: .visible) {
            ForEach([0.5, 0.75, 1.0, 1.25, 1.5, 2.0], id: \.self) { r in
                Button("\(formattedRate(r))x") { vm.setRate(Float(r)) }
            }
            Button("Huỷ", role: .cancel) {}
        }
        .confirmationDialog("Chọn server", isPresented: $showServerMenu, titleVisibility: .visible) {
            ForEach(Array(playerStore.servers.enumerated()), id: \.offset) { idx, s in
                Button(s.serverName) {
                    playerStore.switchServer(to: idx)
                }
            }
            Button("Huỷ", role: .cancel) {}
        }
    }

    // MARK: - Load stream
    private func loadCurrentStream() {
        guard let ep = playerStore.activeEpisode else { return }
        guard let url = streamURL(from: ep) else {
            vm.errorMsg = "Không có link stream cho tập này."
            return
        }
        vm.errorMsg = nil
        vm.load(url: url, startTime: playerStore.startTime)
        didLoad = true
    }

    private func streamURL(from ep: Episode) -> URL? {
        if let m = ep.linkM3U8, !m.isEmpty { return URL(string: m) }
        if let e = ep.linkEmbed, !e.isEmpty { return URL(string: e) }
        return nil
    }

    // MARK: - Controls
    private func controlsLayer(geo: GeometryProxy) -> some View {
        VStack {
            topBar
            Spacer()
            centerControls
            Spacer()
            bottomBar
        }
        .padding(.horizontal, 16)
        .padding(.top, geo.safeAreaInsets.top + 8)
        .padding(.bottom, geo.safeAreaInsets.bottom + 12)
        .background(
            LinearGradient(
                colors: [.black.opacity(0.7), .clear, .clear, .black.opacity(0.8)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
        )
        .contentShape(Rectangle())
        .onTapGesture { vm.toggleControls() }
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 36, height: 36)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
            }

            VStack(alignment: .leading, spacing: 1) {
                Text(playerStore.movie?.name ?? "")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                if let ep = playerStore.activeEpisode {
                    Text(ep.name)
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.7))
                        .lineLimit(1)
                }
            }
            Spacer()

            if playerStore.servers.count > 1 {
                Button { showServerMenu = true } label: {
                    Image(systemName: "server.rack")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.white)
                        .frame(width: 36, height: 36)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                }
            }
        }
    }

    private var centerControls: some View {
        HStack(spacing: 44) {
            Button { vm.skip(-10) } label: {
                Image(systemName: "gobackward.10")
                    .font(.system(size: 30))
                    .foregroundColor(.white)
            }

            Button { vm.togglePlayPause() } label: {
                Image(systemName: vm.isBuffering ? "hourglass" : (vm.isPlaying ? "pause.fill" : "play.fill"))
                    .font(.system(size: 44))
                    .foregroundColor(.white)
                    .frame(width: 72, height: 72)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
            }

            Button { vm.skip(10) } label: {
                Image(systemName: "goforward.10")
                    .font(.system(size: 30))
                    .foregroundColor(.white)
            }
        }
    }

    private var bottomBar: some View {
        VStack(spacing: 10) {
            HStack {
                Text(formatTime(vm.currentTime))
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundColor(.white)
                Spacer()
                Text(formatTime(vm.duration))
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundColor(.white.opacity(0.7))
            }

            SeekBar(
                value: vm.currentTime,
                total: vm.duration,
                onSeek: { vm.seek(to: $0) },
                onEditingChanged: { editing in
                    if editing {
                        vm.showControls = true
                        vm.controlsOpacity = 1
                    }
                }
            )

            HStack(spacing: 22) {
                Button { showSpeedMenu = true } label: {
                    Text("\(formattedRate(Double(vm.playbackRate)))x")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                }

                Button { showEpisodeSheet = true } label: {
                    Image(systemName: "list.bullet")
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                }

                Spacer()

                if playerStore.hasPrev {
                    Button { playerStore.prevEpisode() } label: {
                        Image(systemName: "backward.end.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.white)
                    }
                }
                if playerStore.hasNext {
                    Button { playerStore.nextEpisode() } label: {
                        Image(systemName: "forward.end.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.white)
                    }
                }

                Button { toggleOrientation() } label: {
                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                }
            }
        }
    }

    private var episodeSheet: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 80, maximum: 110), spacing: 8)],
                    spacing: 8
                ) {
                    ForEach(playerStore.episodes, id: \.slug) { ep in
                        Button {
                            playerStore.selectEpisode(ep)
                            showEpisodeSheet = false
                        } label: {
                            Text(ep.name)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(
                                    ep.slug == playerStore.activeEpisode?.slug
                                    ? Theme.accent : Theme.text
                                )
                                .lineLimit(1)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(
                                    ep.slug == playerStore.activeEpisode?.slug
                                    ? Theme.accent.opacity(0.15) : Theme.surface2
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
            }
            .background(Theme.bg)
            .navigationTitle("Chọn tập")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Đóng") { showEpisodeSheet = false }
                        .foregroundColor(Theme.accent)
                }
            }
        }
    }

    private func errorOverlay(_ msg: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 34))
                .foregroundColor(.orange)
            Text(msg)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            Button("Đóng") { dismiss() }
                .foregroundColor(Theme.accent)
        }
        .padding(30)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .padding(40)
    }

    private func toggleOrientation() {
        let current = UIDevice.current.orientation
        let target: UIInterfaceOrientation = current.isLandscape ? .portrait : .landscapeRight
        UIDevice.current.setValue(target.rawValue, forKey: "orientation")
        UIViewController.attemptRotationToDeviceOrientation()
    }

    private func formatTime(_ t: Double) -> String {
        guard t.isFinite, t > 0 else { return "00:00" }
        let total = Int(t)
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        return h > 0
            ? String(format: "%d:%02d:%02d", h, m, s)
            : String(format: "%02d:%02d", m, s)
    }

    private func formattedRate(_ r: Double) -> String {
        r == floor(r) ? String(format: "%.0f", r) : String(format: "%.2g", r)
    }
}

// MARK: - AVPlayer UIView wrapper
struct VideoPlayerView: UIViewRepresentable {
    let player: AVPlayer

    class PlayerUIView: UIView {
        private let playerLayer = AVPlayerLayer()
        init(player: AVPlayer) {
            super.init(frame: .zero)
            playerLayer.player = player
            playerLayer.videoGravity = .resizeAspect
            layer.addSublayer(playerLayer)
        }
        required init?(coder: NSCoder) { fatalError() }
        override func layoutSubviews() {
            super.layoutSubviews()
            playerLayer.frame = bounds
        }
    }

    func makeUIView(context: Context) -> PlayerUIView {
        PlayerUIView(player: player)
    }
    func updateUIView(_ uiView: PlayerUIView, context: Context) {}
}

// MARK: - SeekBar
private struct SeekBar: View {
    let value: Double
    let total: Double
    let onSeek: (Double) -> Void
    let onEditingChanged: (Bool) -> Void

    @State private var dragValue: Double? = nil
    @State private var isDragging = false

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let progress = total > 0 ? CGFloat((dragValue ?? value) / total) : 0
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.25)).frame(height: 4)
                Capsule().fill(Theme.accent)
                    .frame(width: max(0, min(width, width * progress)), height: 4)
                Circle()
                    .fill(Theme.accent)
                    .frame(width: isDragging ? 16 : 12, height: isDragging ? 16 : 12)
                    .offset(x: max(0, min(width, width * progress)) - (isDragging ? 8 : 6))
            }
            .frame(height: 24)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { g in
                        isDragging = true
                        let ratio = max(0, min(1, g.location.x / width))
                        dragValue = ratio * total
                        onEditingChanged(true)
                    }
                    .onEnded { g in
                        let ratio = max(0, min(1, g.location.x / width))
                        let target = ratio * total
                        dragValue = nil
                        isDragging = false
                        onSeek(target)
                        onEditingChanged(false)
                    }
            )
        }
        .frame(height: 24)
    }
}
