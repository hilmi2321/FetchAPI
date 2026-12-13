import SwiftUI

struct TVList: View {
    @StateObject private var viewModel = TVListViewModel()
    @StateObject private var favorites = FavoritesStore.shared
    @State private var searchText = ""
    @State private var ratingFilter = false
    @State private var selectedYear: String?

    private var availableYears: [String] {
        Array(Set(viewModel.tvs.map { year(from: $0.first_air_date) }.filter { $0 != "Unknown" }))
            .sorted(by: >)
    }

    var body: some View {
        NavigationView {
            List(viewModel.tvs.filter { tv in
                (searchText.isEmpty || tv.title.localizedCaseInsensitiveContains(searchText)) &&
                (!ratingFilter || tv.vote_average >= 7) &&
                (selectedYear == nil || year(from: tv.first_air_date) == selectedYear)
            }, id: \.id) { tv in
                NavigationLink(destination: TVDetailView(tv: tv)) {
                    HStack(spacing: 12) {
                        poster(tv.posterPath)
                        VStack(alignment: .leading, spacing: 6) {
                            Text(tv.title).font(.title2)
                            Text("First Air Year: \(year(from: tv.first_air_date))")
                                .font(.subheadline)
                            Text("Vote Average: \(String(format: "%.1f", tv.vote_average))")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                            Button { favorites.toggleTV(tv.id) } label: {
                                Image(systemName: favorites.containsTV(tv.id) ? "heart.fill" : "heart")
                                    .foregroundColor(.red)
                            }
                            .buttonStyle(.plain)
                        }
                        Spacer(minLength: 0)
                    }
                }
                .buttonStyle(.plain)
            }
            .safeAreaInset(edge: .top) {
                HStack(spacing: 10) {
                    HStack {
                        Image(systemName: "magnifyingglass").foregroundColor(.gray)
                        TextField("Search TV shows", text: $searchText)
                    }
                    .padding(10)
                    .background(Color.gray.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    Menu {
                        Button("All years", systemImage: "tv") {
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
            .navigationTitle("TV Shows")
        }
        .onAppear {
            Task { await viewModel.fetchTV() }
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
