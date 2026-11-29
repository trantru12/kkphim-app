import SwiftUI
import SDWebImageSwiftUI

struct LibraryView: View {
    @EnvironmentObject private var library: LibraryStore
    let onMovieTap: (LibraryItem) -> Void

    @State private var tab: LibraryType = .watching

    var body: some View {
        VStack(spacing: 0) {
            segmented

            ScrollView {
                let items = library.items(of: tab)
                if items.isEmpty {
                    emptyState
                } else {
                    LazyVStack(spacing: 10) {
                        ForEach(items) { item in
                            LibraryRow(item: item) {
                                onMovieTap(item)
                            } onDelete: {
                                withAnimation { library.remove(id: item.id) }
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                }
            }
        }
        .background(Theme.bg.ignoresSafeArea())
    }

    private var segmented: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(LibraryType.allCases, id: \.self) { t in
                    Button { tab = t } label: {
                        Text(t.label)
                            .font(.system(size: 13, weight: .medium))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(t == tab ? Theme.accent : Theme.surface2)
                            .foregroundColor(t == tab ? .white : Theme.text)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: emptyIcon)
                .font(.system(size: 40))
                .foregroundColor(Theme.textDim)
            Text(emptyTitle)
                .foregroundColor(Theme.textDim)
            Text(emptySubtitle)
                .font(.system(size: 12))
                .foregroundColor(Theme.textDim.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 80)
    }

    private var emptyIcon: String {
        switch tab {
        case .watching:   return "play.circle"
        case .watched:    return "checkmark.circle"
        case .watchLater: return "bookmark"
        case .favorite:   return "heart"
        }
    }

    private var emptyTitle: String {
        switch tab {
        case .watching:   return "Chưa có phim đang xem"
        case .watched:    return "Chưa có phim đã xem"
        case .watchLater: return "Danh sách xem sau trống"
        case .favorite:   return "Chưa có phim yêu thích"
        }
    }

    private var emptySubtitle: String {
        switch tab {
        case .watching:   return "Nhấn phát một bộ phim để bắt đầu."
        case .watched:    return "Phim xem xong sẽ xuất hiện ở đây."
        case .watchLater: return "Nhấn biểu tượng bookmark ở trang chi tiết phim."
        case .favorite:   return "Nhấn biểu tượng trái tim ở trang chi tiết phim."
        }
    }
}

private struct LibraryRow: View {
    let item: LibraryItem
    let onTap: () -> Void
    let onDelete: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                WebImage(url: item.posterURL.flatMap { URL(string: $0) })
                    .resizable()
                    .indicator(.activity)
                    .scaledToFill()
                    .frame(width: 64, height: 92)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                VStack(alignment: .leading, spacing: 5) {
                    Text(item.movieName)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Theme.text)
                        .lineLimit(2)

                    if let p = item.progress {
                        Text(p.episodeName)
                            .font(.system(size: 11))
                            .foregroundColor(Theme.textDim)
                            .lineLimit(1)

                        if p.duration > 0 {
                            progressBar(p)
                        }
                    }

                    Text("Đã lưu \(relativeDate(item.addedDate))")
                        .font(.system(size: 10))
                        .foregroundColor(Theme.textDim.opacity(0.7))
                }
                Spacer()
            }
            .padding(10)
            .kkCard()
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(role: .destructive, action: onDelete) {
                Label("Xoá khỏi danh sách", systemImage: "trash")
            }
        }
    }

    private func progressBar(_ p: WatchProgress) -> some View {
        let ratio = max(0, min(1, p.currentTime / p.duration))
        return GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.surface2)
                Capsule().fill(Theme.accent)
                    .frame(width: geo.size.width * CGFloat(ratio))
            }
        }
        .frame(height: 3)
        .padding(.top, 2)
    }

    private func relativeDate(_ d: Date) -> String {
        let f = RelativeDateTimeFormatter()
        f.locale = Locale(identifier: "vi_VN")
        f.unitsStyle = .short
        return f.localizedString(for: d, relativeTo: Date())
    }
}
