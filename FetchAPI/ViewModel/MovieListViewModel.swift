//
//  MovieListViewModel.swift
//  FetchAPI
//
//  Created by Muhamad Hilmi Firdaus on 10/08/25.
//

import Foundation
import Combine

@MainActor
class MovieListViewModel: ObservableObject {
    @Published var movies: [Movie] = []
    @Published private(set) var isLoading = false
    private var currentPage = 0
    private var totalPages = 1
    var hasMorePages: Bool { currentPage < totalPages }
    
    func fetchMovies() async {
        guard !isLoading, currentPage < totalPages else { return }
        isLoading = true
        defer { isLoading = false }

        guard let apiKey = TMDBConfiguration.apiKey else {
            print("Missing TMDB_API_KEY. Set it in FetchAPI/Secrets.xcconfig.")
            return
        }
        let language = "en-US"
        let page = currentPage + 1
        var components = URLComponents(string: "https://api.themoviedb.org/3/discover/movie")
        components?.queryItems = [
            URLQueryItem(name: "api_key", value: apiKey),
            URLQueryItem(name: "language", value: language),
            URLQueryItem(name: "page", value: "\(page)")
        ]
        guard let url = components?.url else {
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 10
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else {
                print("TMDB returned an invalid response while fetching movies .")
                return
            }
            guard (200...299).contains(httpResponse.statusCode) else {
                let apiError = try? JSONDecoder().decode(TMDBErrorResponse.self, from: data)
                let message = apiError?.status_message ?? String(data: data, encoding: .utf8) ?? "Unknown API error"
                print("TMDB error (HTTP \(httpResponse.statusCode)): \(message)")
                return
            }
            let decodedResponse = try JSONDecoder().decode(MovieResponse.self, from: data)
            let newMovies = decodedResponse.results.map { movie in
                Movie(id: movie.id, title: movie.title, overview: movie.overview, release_date:movie.release_date, vote_average:movie.vote_average ,posterPath: movie.poster_path)
            }
            self.movies.append(contentsOf: newMovies)
            self.currentPage = decodedResponse.page ?? page
            self.totalPages = decodedResponse.total_pages ?? page
        } catch {
            print("Error fetching movies: \(error.localizedDescription)")
        }
    }
}
