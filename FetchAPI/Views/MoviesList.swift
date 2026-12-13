import SwiftUI

struct MoviesList: View {
    @StateObject private var viewModel = MovieListViewModel()
    @StateObject private var favorites = FavoritesStore.shared
    @State private var searchText = ""
    @State private var ratingFilter = false
    @State private var selectedYear: String?

    private var availableYears: [String] {
        Array(Set(viewModel.movies.map { year(from: $0.release_date) }.filter { $0 != "Unknown" }))
            .sorted(by: >)
    }

    private var displayedMovies: [Movie] {
        viewModel.movies.filter { movie in
            (searchText.isEmpty || movie.title.localizedCaseInsensitiveContains(searchText)) &&
            (!ratingFilter || movie.vote_average >= 7) &&
            (selectedYear == nil || year(from: movie.release_date) == selectedYear)
        }
    }

    var body: some View {
        NavigationView {
            List {
                ForEach(displayedMovies) { movie in
                    NavigationLink(destination: MovieDetailView(movie: movie)) {
                        HStack(spacing: 12) {
                            poster(movie.posterPath)
                            VStack(alignment: .leading, spacing: 6) {
                                Text(movie.title).font(.title2)
                                Text("Release Year: \(year(from: movie.release_date))")
                                    .font(.subheadline)
                                Text("Vote Average: \(String(format: "%.1f", movie.vote_average))")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                Button { favorites.toggleMovie(movie.id) } label: {
                                    Image(systemName: favorites.containsMovie(movie.id) ? "heart.fill" : "heart")
                                        .foregroundColor(.red)
                                }
                                .buttonStyle(.plain)
                            }
                            Spacer(minLength: 0)
                        }
                    }
                    .buttonStyle(.plain)
                }

                if viewModel.hasMorePages {
                    HStack {
                        Spacer()
                        Button {
                            Task { await viewModel.fetchMovies() }
                        } label: {
                            if viewModel.isLoading {
                                ProgressView()
                            } else {
                                Text("Load more movies")
                            }
                        }
                        .disabled(viewModel.isLoading)
                        Spacer()
                    }
                }
            }
            .safeAreaInset(edge: .top) {
                HStack(spacing: 10) {
                    HStack {
                        Image(systemName: "magnifyingglass").foregroundColor(.gray)
                        TextField("Search movies", text: $searchText)
                    }
                    .padding(10)
                    .background(Color.gray.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    Menu {
                        Button("All years", systemImage: "film") {
                            selectedYear = nil
                            ratingFilter = false
                        }
                        Button("Top rated (7+)", systemImage: "star.fill") {
                            selectedYear = nil
                            ratingFilter = true
                        }
                        if !availableYears.isEmpty {
                            Divider()
                            ForEach(availableYears, id: \.self) { year in
                                Button(year, systemImage: selectedYear == year ? "checkmark" : "calendar") {
                                    selectedYear = year
                                    ratingFilter = false
                                }
                            }
                        }
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease")
                            .frame(width: 42, height: 42)
                            .background(Color.gray.opacity(0.12))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
                .background(.background)
            }
            .navigationTitle("Movies")
        }
        .onAppear {
            Task { await viewModel.fetchMovies() }
        }
    }

    private func poster(_ path: String) -> some View {
        AsyncImage(url: URL(string: "https://image.tmdb.org/t/p/w500\(path)")) { image in
            image.resizable().scaledToFit()
        } placeholder: {
            Image(systemName: "photo").resizable().scaledToFit().foregroundColor(.gray)
        }
        .frame(width: 100, height: 150)
        .cornerRadius(12)
    }

    private func year(from date: String) -> String {
        date.split(separator: "-").first.map(String.init) ?? (date.isEmpty ? "Unknown" : date)
    }
}
