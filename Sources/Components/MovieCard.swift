import SwiftUI
import SDWebImageSwiftUI

struct MovieCard: View {
    let movie: Movie
    var width: CGFloat = 110

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ZStack(alignment: .topTrailing) {
                WebImage(url: movie.posterFullURL)
                    .resizable()
                    .indicator(.activity)
                    .transition(.fade(duration: 0.25))
                    .scaledToFill()
                    .frame(width: width, height: width * 1.5)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                if !movie.cleanEpisodeText.isEmpty {
                    Text(movie.cleanEpisodeText)
                        .font(.system(size: 10, weight: .bold))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Theme.accent.opacity(0.9))
                        .foregroundColor(.white)
                        .clipShape(Capsule())
                        .padding(6)
                }
            }

            Text(movie.name)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Theme.text)
                .lineLimit(2)
                .frame(width: width, alignment: .leading)

            if let y = movie.year {
                Text("\(String(y))")
                    .font(.system(size: 10))
                    .foregroundColor(Theme.textDim)
            }
        }
        .frame(width: width)
    }
}

struct MovieCardWide: View {
    let movie: Movie

    var body: some View {
        HStack(spacing: 12) {
            WebImage(url: movie.posterFullURL)
                .resizable()
                .indicator(.activity)
                .scaledToFill()
                .frame(width: 70, height: 100)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(movie.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Theme.text)
                    .lineLimit(2)
                if let o = movie.originName, !o.isEmpty {
                    Text(o)
                        .font(.system(size: 12))
                        .foregroundColor(Theme.textDim)
                        .lineLimit(1)
                }
                HStack(spacing: 8) {
                    if let y = movie.year {
                        Text("\(String(y))").font(.system(size: 11))
                    }
                    if let q = movie.quality, !q.isEmpty {
                        Text(q).font(.system(size: 11, weight: .semibold))
                            .foregroundColor(Theme.gold)
                    }
                    if !movie.cleanEpisodeText.isEmpty {
                        Text(movie.cleanEpisodeText).font(.system(size: 11))
                    }
                }
                .foregroundColor(Theme.textDim)
            }
            Spacer()
        }
        .padding(10)
        .kkCard()
    }
}

struct MovieSkeletonCard: View {
    var width: CGFloat = 110
    var body: some View {
        RoundedRectangle(cornerRadius: 10)
            .fill(Theme.surface2)
            .frame(width: width, height: width * 1.5)
            .shimmering()
    }
}

extension View {
    func shimmering() -> some View {
        self.modifier(ShimmerModifier())
    }
}

struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = -1
    func body(content: Content) -> some View {
        content
            .overlay(
                LinearGradient(
                    gradient: Gradient(colors: [.clear, Color.white.opacity(0.08), .clear]),
                    startPoint: .leading, endPoint: .trailing
                )
                .offset(x: phase * 300)
                .mask(content)
            )
            .onAppear {
                withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) {
                    phase = 1
                }
            }
    }
}
