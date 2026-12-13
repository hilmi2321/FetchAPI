import SwiftUI

struct TVDetailView: View {
    let tv: TV
    @StateObject private var favorites = FavoritesStore.shared

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                AsyncImage(url: URL(string: "https://image.tmdb.org/t/p/w500\(tv.posterPath)")) { image in
                    image.resizable().scaledToFit()
                } placeholder: {
                    Image(systemName: "photo").resizable().scaledToFit().foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 360)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .center) {
                        Text(tv.title)
                            .font(.title)
                            .bold()
                        Spacer()
                        favoriteButton
                    }

                    HStack {
                        Text("First air year: \(year(from: tv.first_air_date))")
                            .foregroundColor(.secondary)
                        Spacer()
                        Label(String(format: "%.1f / 10", tv.vote_average), systemImage: "star.fill")
                            .foregroundColor(.orange)
                    }
                }

                Text("Overview").font(.title2).bold()
                Text(tv.overview.isEmpty ? "No overview available." : tv.overview)
                    .foregroundColor(.secondary)
            }
            .padding()
        }
        .navigationTitle("TV Details")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var favoriteButton: some View {
        Button { favorites.toggleTV(tv.id) } label: {
            Image(systemName: favorites.containsTV(tv.id) ? "heart.fill" : "heart")
                .font(.title2)
                .foregroundColor(.red)
        }
        .buttonStyle(.plain)
    }

    private func year(from date: String) -> String {
        date.split(separator: "-").first.map(String.init) ?? (date.isEmpty ? "Unknown" : date)
    }
}
