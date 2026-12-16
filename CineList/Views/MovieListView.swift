import SwiftUI

private let carouselCardWidth: CGFloat = 140
private let carouselCount = 8
private let placeholderMovieCount = 6
private let placeholderMovieTitle = "Movie title"

struct MovieListView: View {
    @State private var viewModel: MovieListViewModel
    private let loadDetails: MovieDetailsLoader

    init(viewModel: MovieListViewModel, loadDetails: @escaping MovieDetailsLoader) {
        _viewModel = State(initialValue: viewModel)
        self.loadDetails = loadDetails
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("CineList")
                .navigationDestination(for: Movie.self, destination: detailScreen)
        }
        .task { await viewModel.loadIfNeeded() }
    }

    private func detailScreen(_ movie: Movie) -> some View {
        MovieDetailView(movie: movie, loadDetails: loadDetails)
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            MovieHub(movies: makePlaceholderMovies())
                .redacted(reason: .placeholder)
                .allowsHitTesting(false)
        case .loaded:
            if viewModel.movies.isEmpty {
                ContentUnavailableView("No movies", systemImage: symbolNameMovies)
            } else {
                MovieHub(movies: viewModel.movies)
            }
        case .failed:
            ErrorView(title: "Could not load movies", message: viewModel.errorMessage) {
                Task { await viewModel.load() }
            }
        }
    }
}

/// Carousel on top ("Trending"), two more category sections below.
struct MovieHub: View {
    let movies: [Movie]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: spacingExtraLarge) {
                section(title: "🔥 Trending Now", movies: trending, style: .carousel)
                section(title: "⭐ Top Rated", movies: topRated, style: .list)
                section(title: "🎬 Also Popular", movies: others, style: .list)
            }
            .padding(.vertical)
        }
    }

    private var trending: [Movie] {
        Array(movies.prefix(carouselCount))
    }

    private var topRated: [Movie] {
        let sorted = movies.sorted { $0.voteAverage > $1.voteAverage }
        return Array(sorted.prefix(4))
    }

    private var others: [Movie] {
        Array(movies.dropFirst(carouselCount))
    }

    @ViewBuilder
    private func section(title: String, movies: [Movie], style: SectionStyle) -> some View {
        if !movies.isEmpty {
            VStack(alignment: .leading, spacing: spacingLarge) {
                Text(title)
                    .font(.title3.bold())
                    .padding(.horizontal)
                switch style {
                case .carousel:
                    carousel(movies)
                case .list:
                    list(movies)
                }
            }
        }
    }

    private func carousel(_ movies: [Movie]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: spacingLarge) {
                ForEach(movies) { movie in
                    NavigationLink(value: movie) {
                        MovieCardView(movie: movie)
                            .frame(width: carouselCardWidth)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
        }
    }

    private func list(_ movies: [Movie]) -> some View {
        VStack(spacing: spacingLarge) {
            ForEach(movies) { movie in
                NavigationLink(value: movie) {
                    MovieRowCard(movie: movie)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal)
    }
}

enum SectionStyle {
    case carousel
    case list
}

/// Movies with only an id and a title. `.redacted` draws the title as a gray bar,
/// so only its length matters.
private func makePlaceholderMovies() -> [Movie] {
    var placeholderMovies: [Movie] = []
    for movieId in 1...placeholderMovieCount {
        let placeholderMovie = Movie(
            id: movieId,
            title: placeholderMovieTitle,
            overview: "",
            releaseDate: "",
            posterPath: nil,
            voteAverage: 0,
            genreIds: []
        )
        placeholderMovies.append(placeholderMovie)
    }
    return placeholderMovies
}

#Preview {
    MovieListView(
        viewModel: MovieListViewModel(loadMovies: fetchPopularMovies),
        loadDetails: fetchMovieDetails
    )
    .modelContainer(for: storedModelTypes, inMemory: true)
}
