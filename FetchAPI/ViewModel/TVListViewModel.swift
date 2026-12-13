//
//  TVListViewModel.swift
//  FetchAPI
//
//  Created by Muhamad Hilmi Firdaus on 12/08/25.
//

import Foundation
import Combine

class TVListViewModel:ObservableObject{
    @Published var tvs: [TV] = []
    func fetchTV() async {
        guard let apiKey = TMDBConfiguration.apiKey else {
            print("Missing TMDB_API_KEY. Set it in FetchAPI/Secrets.xcconfig.")
            return
        }
        var components = URLComponents(string: "https://api.themoviedb.org/3/discover/tv")
        components?.queryItems = [
            URLQueryItem(name: "api_key", value: apiKey),
            URLQueryItem(name: "include_adult", value: "false"),
            URLQueryItem(name: "include_null_first_air_dates", value: "true"),
            URLQueryItem(name: "language", value: "en-US"),
            URLQueryItem(name: "page", value: "1"),
            URLQueryItem(name: "sort_by", value: "popularity.desc")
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
                print("TMDB returned an invalid response while fetching TV shows .")
                return
            }
            guard (200...299).contains(httpResponse.statusCode) else {
                let apiError = try? JSONDecoder().decode(TMDBErrorResponse.self, from: data)
                let message = apiError?.status_message ?? String(data: data, encoding: .utf8) ?? "Unknown API error"
                print("TMDB error (HTTP \(httpResponse.statusCode)): \(message)")
                return
            }
            let decodedResponse = try JSONDecoder().decode(TVResponse.self, from: data)
            self.tvs = decodedResponse.results.map { tv in
                TV(
                    id: tv.id,
                    title: tv.name,
                    overview: tv.overview,
                    first_air_date: tv.first_air_date,
                    vote_average: tv.vote_average,
                    posterPath: tv.poster_path
                )
            }
        } catch {
            print("Error fetching movies: \(error)")
        }
    }
}
