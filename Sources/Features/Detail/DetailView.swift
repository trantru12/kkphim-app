import SwiftUI
import SDWebImageSwiftUI

struct DetailView: View {
    let slug: String
    let fallbackName: String

    @StateObject private var vm = DetailViewModel()
    @EnvironmentObject private var library: LibraryStore
    @EnvironmentObject private var player: PlayerStore

    @State private var descExpanded = false
    @State private var showPlayer = false

    var body: some View {
        ScrollView {
            if vm.isLoading {
                loadingView
            } else if let err = vm.errorMsg {
                errorView(err)
            } else if let info = vm.info {
                content(info: info)
            }
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle(vm.info?.name ?? fallbackName)
        .navigationBarTitleDisplayMode(.inline)
        .task { await vm.load(slug: slug) }
        .fullScreenCover(isPresented: $showPlayer) {
            PlayerScreen()
                .environmentObject(player)
                .environmentObject(library)
        }
    }

    // MARK: - Content
    private func content(info: MovieDetailInfo) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            backdrop(info: info)
                .frame(height: 260)
                .clipped()

            VStack(alignment: .leading, spacing: 14) {
                titleBlock(info: info)
                metaChips(info: info)
                actionButtons(info: info)
                if let c = info.content, !c.isEmpty {
                    descriptionBlock(c)
                }
                if vm.servers.count > 1 {
                    serverSelector
                }
                episodesBlock(info: info)
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 40)
        }
    }

    // MARK: - Backdrop
    private func backdrop(info: MovieDetailInfo) -> some View {
        ZStack(alignment: .bottom) {
            WebImage(url: DetailView.url(for: info.posterURL))
                .resizable()
                .indicator(.activity)
                .scaledToFill()
            LinearGradient(
                colors: [.clear, Theme.bg.opacity(0.7), Theme.bg],
                startPoint: .center, endPoint: .bottom
            )
        }
    }

    // MARK: - Title
    private func titleBlock(info: MovieDetailInfo) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(info.name)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(Theme.text)
                .lineLimit(3)
            if let o = info.originName, !o.isEmpty {
                Text(o)
                    .font(.system(size: 14))
                    .foregroundColor(Theme.textDim)
                    .lineLimit(2)
            }
        }
    }

    // MARK: - Meta chips
    private func metaChips(info: MovieDetailInfo) -> some View {
        let items: [String] = {
            var out: [String] = []
            if let y = info.year { out.append("\(y)") }
            if let t = info.time, !t.isEmpty { out.append(t) }
            if let q = info.quality, !q.isEmpty { out.append(q) }
            if let s = info.status, !s.isEmpty { out.append(s) }
            if let cur = info.episodeCurrent, !cur.isEmpty { out.append(cur) }
            return out
        }()

        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(items, id: \.self) { t in
                    Text(t)
                        .font(.system(size: 12, weight: .medium))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Theme.surface2)
                        .foregroundColor(Theme.text)
                        .clipShape(Capsule())
                }
            }
        }
    }

    // MARK: - Actions
    private func actionButtons(info: MovieDetailInfo) -> some View {
        let watching = library.contains(slug: info.slug, type: .watchLater)
        let favorite = library.contains(slug: info.slug, type: .favorite)

        return HStack(spacing: 10) {
            Button {
                play(info: info)
            } label: {
                HStack {
                    Image(systemName: "play.fill")
                    Text(playButtonLabel(info: info))
                    Spacer()
                }
                .font(.system(size: 15, weight: .semibold))
                .padding(.vertical, 12)
                .padding(.horizontal, 16)
                .background(Theme.accent)
                .foregroundColor(.white)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)

            iconButton(
                system: watching ? "bookmark.fill" : "bookmark",
                active: watching
            ) {
                toggleLibrary(info: info, type: .watchLater)
            }

            iconButton(
                system: favorite ? "heart.fill" : "heart",
                active: favorite
            ) {
                toggleLibrary(info: info, type: .favorite)
            }
        }
    }

    private func iconButton(system: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: system)
                .font(.system(size: 16, weight: .medium))
                .frame(width: 46, height: 46)
                .background(Theme.surface2)
                .foregroundColor(active ? Theme.accent : Theme.text)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func playButtonLabel(info: MovieDetailInfo) -> String {
        if library.progress(for: info.slug) != nil { return "Xem tiếp" }
        return "Xem ngay"
    }

    // MARK: - Description
    private func descriptionBlock(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Nội dung")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Theme.text)

            Text(text.htmlStripped())
                .font(.system(size: 14))
                .foregroundColor(Theme.textDim)
                .lineLimit(descExpanded ? nil : 3)

            Button(descExpanded ? "Thu gọn" : "Xem thêm") {
                withAnimation(.easeInOut(duration: 0.2)) { descExpanded.toggle() }
            }
            .font(.system(size: 13, weight: .medium))
            .foregroundColor(Theme.accent)
        }
    }

    // MARK: - Server selector
    private var serverSelector: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Server")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Theme.text)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(vm.servers.enumerated()), id: \.offset) { idx, s in
                        Button { vm.setServer(idx) } label: {
                            Text(s.serverName)
                                .font(.system(size: 13, weight: .medium))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(idx == vm.activeServerIndex ? Theme.accent : Theme.surface2)
                                .foregroundColor(idx == vm.activeServerIndex ? .white : Theme.text)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: - Episodes
    private func episodesBlock(info: MovieDetailInfo) -> some View {
        let eps = vm.episodes
        let progress = library.progress(for: info.slug)

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Tập phim")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Theme.text)
                Spacer()
                if let p = progress, !p.episodeName.isEmpty {
                    Text("Đang xem: \(p.episodeName)")
                        .font(.system(size: 12))
                        .foregroundColor(Theme.accent)
                }
            }

            if eps.isEmpty {
                Text("Chưa có tập phim")
                    .font(.system(size: 13))
                    .foregroundColor(Theme.textDim)
                    .padding(.vertical, 10)
            } else {
                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 78, maximum: 110), spacing: 8)],
                    spacing: 8
                ) {
                    ForEach(eps, id: \.slug) { ep in
                        EpisodeChip(
                            episode: ep,
                            isWatched: isWatched(ep, progress: progress),
                            isCurrent: progress?.episodeSlug == ep.slug
                        ) {
                            openEpisode(info: info, ep: ep)
                        }
                    }
                }
            }
        }
    }

    private func isWatched(_ ep: Episode, progress: WatchProgress?) -> Bool {
        guard let p = progress else { return false }
        return p.episodeSlug == ep.slug && p.completed
    }

    // MARK: - Actions
    private func play(info: MovieDetailInfo) {
        let resume = library.progress(for: info.slug)
        if let r = resume,
           let idx = vm.servers.firstIndex(where: { s in
               s.serverData.contains(where: { $0.slug == r.episodeSlug })
           }),
           let ep = vm.servers[idx].serverData.first(where: { $0.slug == r.episodeSlug }) {
            presentPlayer(info: info, server: idx, ep: ep, startTime: r.currentTime)
        } else if let first = vm.episodes.first {
            presentPlayer(info: info, server: vm.activeServerIndex, ep: first, startTime: 0)
        }
    }

    private func openEpisode(info: MovieDetailInfo, ep: Episode) {
        let startTime: Double = {
            if let p = library.progress(for: info.slug), p.episodeSlug == ep.slug {
                return p.currentTime
            }
            return 0
        }()
        presentPlayer(info: info, server: vm.activeServerIndex, ep: ep, startTime: startTime)
    }

    private func presentPlayer(
        info: MovieDetailInfo, server: Int, ep: Episode, startTime: Double
    ) {
        player.open(movie: info, servers: vm.servers, episode: ep, resumeAt: startTime)
        if server != player.activeServerIndex {
            player.switchServer(to: server)
            player.activeEpisode = ep
            player.startTime = startTime
        }
        showPlayer = true
    }

    private func toggleLibrary(info: MovieDetailInfo, type: LibraryType) {
        let movie = Movie(
            id: info.id, name: info.name, slug: info.slug,
            originName: info.originName, posterURL: info.posterURL,
            thumbURL: info.thumbURL, year: info.year,
            modified: nil, episodeCurrent: info.episodeCurrent,
            quality: info.quality, lang: info.lang, time: info.time,
            content: info.content
        )
        library.toggle(movie: movie, type: type)
    }

    // MARK: - Loading / Error
    private var loadingView: some View {
        VStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 0)
                .fill(Theme.surface2)
                .frame(height: 260)
                .shimmering()
            VStack(spacing: 10) {
                ForEach(0..<4, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Theme.surface2)
                        .frame(height: 20)
                        .shimmering()
                }
            }
            .padding(16)
        }
    }

    private func errorView(_ msg: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 34)).foregroundColor(Theme.textDim)
            Text(msg).foregroundColor(Theme.textDim)
            Button("Thử lại") {
                Task { await vm.retry(slug: slug) }
            }.foregroundColor(Theme.accent)
        }
        .padding(40)
    }

    static func url(for string: String?) -> URL? {
        guard let s = string, !s.isEmpty else { return nil }
        if s.hasPrefix("http") { return URL(string: s) }
        return URL(string: "https://phimimg.com/\(s.trimmingCharacters(in: CharacterSet(charactersIn: "/")))")
    }
}

// MARK: - Episode chip
private struct EpisodeChip: View {
    let episode: Episode
    let isWatched: Bool
    let isCurrent: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            Text(episode.name)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(textColor)
                .lineLimit(1)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .background(bgColor)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(isCurrent ? Theme.accent : Color.clear, lineWidth: 1.2)
                )
        }
        .buttonStyle(.plain)
    }

    private var bgColor: Color {
        if isCurrent { return Theme.accent.opacity(0.15) }
        if isWatched { return Theme.surface2.opacity(0.5) }
        return Theme.surface2
    }

    private var textColor: Color {
        if isCurrent { return Theme.accent }
        if isWatched { return Theme.textDim }
        return Theme.text
    }
}

// MARK: - HTML strip helper
extension String {
    func htmlStripped() -> String {
        guard let data = self.data(using: .utf8) else { return self }
        let options: [NSAttributedString.DocumentReadingOptionKey: Any] = [
            .documentType: NSAttributedString.DocumentType.html,
            .characterEncoding: String.Encoding.utf8.rawValue
        ]
        if let attr = try? NSAttributedString(data: data, options: options, documentAttributes: nil) {
            return attr.string.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return self.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
