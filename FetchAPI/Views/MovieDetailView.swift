import SwiftUI

struct MovieDetailView: View {
    let movie: Movie
    @StateObject private var favorites = FavoritesStore.shared

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                AsyncImage(url: URL(string: "https://image.tmdb.org/t/p/w500\(movie.posterPath)")) { image in
                    image.resizable().scaledToFit()
                } placeholder: {
                    Image(systemName: "photo").resizable().scaledToFit().foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 360)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .center) {
                        Text(movie.title)
                            .font(.title)
                            .bold()
                        Spacer()
                        favoriteButton
                    }

                    HStack {
                        Text("Release year: \(year(from: movie.release_date))")
                            .foregroundColor(.secondary)
                        Spacer()
                        Label(String(format: "%.1f / 10", movie.vote_average), systemImage: "star.fill")
                            .foregroundColor(.orange)
                    }
                }
                Text("Overview").font(.title2).bold()
                Text(movie.overview.isEmpty ? "No overview available." : movie.overview)
                    .foregroundColor(.secondary)
            }
            .padding()
        }
        .navigationTitle("Movie Details")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var favoriteButton: some View {
        Button { favorites.toggleMovie(movie.id) } label: {
            Image(systemName: favorites.containsMovie(movie.id) ? "heart.fill" : "heart")
                .font(.title2)
                .foregroundColor(.red)
        }
        .buttonStyle(.plain)
    }

    private func year(from date: String) -> String {
        date.split(separator: "-").first.map(String.init) ?? (date.isEmpty ? "Unknown" : date)
    }
}
