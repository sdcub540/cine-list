import SwiftUI

private let rowPosterWidth: CGFloat = 80
private let rowPosterHeight: CGFloat = 120
private let rowCornerRadius: CGFloat = 12
private let rowShadowColor = Color.black.opacity(0.08)
private let rowShadowRadius: CGFloat = 6

/// Horizontal movie row: poster on the left, title and rating on the right.
struct MovieRowCard: View {
    let movie: Movie

    var body: some View {
        HStack(alignment: .top, spacing: spacingLarge) {
            poster
            text
            Spacer(minLength: 0)
        }
        .padding(spacingLarge)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: rowCornerRadius))
        .shadow(color: rowShadowColor, radius: rowShadowRadius, y: 2)
    }

    private var poster: some View {
        PosterView(movie: movie)
            .frame(width: rowPosterWidth, height: rowPosterHeight)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var text: some View {
        VStack(alignment: .leading, spacing: spacingSmall) {
            Text(movie.title)
                .font(.headline)
                .lineLimit(2)
            Text(movieSubtitle(movie))
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack(spacing: spacingTiny) {
                Image(systemName: symbolNameRatingStar)
                    .foregroundStyle(.tint)
                Text(String(format: "%.1f", movie.voteAverage))
                    .font(.caption.bold())
            }
            .padding(.top, spacingTiny)
        }
    }
}
