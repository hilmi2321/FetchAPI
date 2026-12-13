import SwiftUI

private enum FavoriteDestination: Hashable {
    case movie(Int)
    case tv(Int)
}

struct FavoritesView: View {
    @StateObject private var favorites = FavoritesStore.shared
    @StateObject private var moviesModel = MovieListViewModel()
    @StateObject private var tvModel = TVListViewModel()
    @State private var selection = "Movie"
    @State private var navigationPath: [FavoriteDestination] = []

    var body: some View {
        NavigationStack(path: $navigationPath) {
            VStack {
                Picker("Favorite type", selection: $selection) {
                    Text("Movie").tag("Movie")
                    Text("TV").tag("TV")
                }
                .pickerStyle(.segmented)
                .padding()

                if selection == "Movie" {
                    List(moviesModel.movies.filter { favorites.movieIDs.contains($0.id) }) { movie in
                        favoriteRow(
                            posterPath: movie.posterPath,
                            title: movie.title,
                            year: year(from: movie.release_date),
                            isFavorite: favorites.containsMovie(movie.id),
                            toggleFavorite: { favorites.toggleMovie(movie.id) },
                            openDetail: { navigationPath.append(.movie(movie.id)) }
                        )
                    }
                } else {
                    List(tvModel.tvs.filter { favorites.tvIDs.contains($0.id) }, id: \.id) { tv in
                        favoriteRow(
                            posterPath: tv.posterPath,
                            title: tv.title,
                            year: year(from: tv.first_air_date),
                            isFavorite: favorites.containsTV(tv.id),
                            toggleFavorite: { favorites.toggleTV(tv.id) },
                            openDetail: { navigationPath.append(.tv(tv.id)) }
                        )
                    }
                }
            }
            .navigationTitle("Favorites")
            .navigationDestination(for: FavoriteDestination.self) { destination in
                switch destination {
                case .movie(let id):
                    if let movie = moviesModel.movies.first(where: { $0.id == id }) {
                        MovieDetailView(movie: movie)
                    }
                case .tv(let id):
                    if let tv = tvModel.tvs.first(where: { $0.id == id }) {
                        TVDetailView(tv: tv)
                    }
                }
            }
        }
        .onAppear {
            Task { await moviesModel.fetchMovies(); await tvModel.fetchTV() }
        }
    }

    private func favoriteRow(
        posterPath: String,
        title: String,
        year: String,
        isFavorite: Bool,
        toggleFavorite: @escaping () -> Void,
        openDetail: @escaping () -> Void
    ) -> some View {
        HStack(spacing: 10) {
            poster(posterPath)
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(title).font(.headline)
                    Spacer(minLength: 8)
                    Button(action: toggleFavorite) {
                        Image(systemName: isFavorite ? "heart.fill" : "heart")
                            .foregroundColor(.red)
                    }
                    .buttonStyle(.plain)
                }
                HStack {
                    Text(year).font(.subheadline)
                    Spacer(minLength: 8)
                    Button(action: openDetail) {
                        Image(systemName: "chevron.right")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func poster(_ path: String) -> some View {
        AsyncImage(url: URL(string: "https://image.tmdb.org/t/p/w500\(path)")) { image in
            image.resizable().scaledToFit()
        } placeholder: {
            Image(systemName: "photo").resizable().scaledToFit().foregroundColor(.gray)
        }
        .frame(width: 60, height: 90)
        .cornerRadius(8)
    }

    private func year(from date: String) -> String {
        date.split(separator: "-").first.map(String.init) ?? (date.isEmpty ? "Unknown" : date)
    }
}
