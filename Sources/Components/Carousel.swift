import SwiftUI
import SDWebImageSwiftUI

struct HeroCarousel: View {
    let movies: [Movie]
    let onTap: (Movie) -> Void
    @State private var index: Int = 0

    var body: some View {
        TabView(selection: $index) {
            ForEach(Array(movies.prefix(8).enumerated()), id: \.offset) { i, m in
                ZStack(alignment: .bottomLeading) {
                    WebImage(url: m.thumbFullURL)
                        .resizable()
                        .indicator(.activity)
                        .scaledToFill()
                        .frame(height: 220)
                        .clipped()
                        .overlay(
                            LinearGradient(
                                colors: [.clear, Theme.bg.opacity(0.6), Theme.bg],
                                startPoint: .center, endPoint: .bottom
                            )
                        )

                    VStack(alignment: .leading, spacing: 6) {
                        Text(m.name)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                            .lineLimit(2)
                        HStack(spacing: 8) {
                            if let y = m.year {
                                Text("\(String(y))").font(.system(size: 12))
                            }
                            if let q = m.quality, !q.isEmpty {
                                Text(q).font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(Theme.gold)
                            }
                            if !m.cleanEpisodeText.isEmpty {
                                Text(m.cleanEpisodeText).font(.system(size: 12))
                            }
                        }
                        .foregroundColor(Theme.textDim)
                    }
                    .padding(16)
                }
                .tag(i)
                .onTapGesture { onTap(m) }
            }
        }
        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
        .frame(height: 220)
        .overlay(alignment: .bottomTrailing) {
            HStack(spacing: 5) {
                ForEach(0..<min(movies.count, 8), id: \.self) { i in
                    Circle()
                        .fill(i == index ? Theme.accent : Color.white.opacity(0.35))
                        .frame(width: i == index ? 14 : 6, height: 6)
                        .animation(.easeInOut(duration: 0.2), value: index)
                }
            }
            .padding(.trailing, 16)
            .padding(.bottom, 12)
        }
    }
}
