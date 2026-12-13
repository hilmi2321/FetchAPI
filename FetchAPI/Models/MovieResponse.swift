//
//  MovieResponse.swift
//  FetchAPI
//
//  Created by Muhamad Hilmi Firdaus on 10/08/25.
//

import Foundation


struct MovieResponse: Decodable {
    let results: [MovieData]
    let page: Int?
    let total_pages: Int?
}


struct MovieData: Decodable {
    let id: Int
    let title: String
    let overview: String
    let release_date: String
    let vote_average: Double
    let poster_path: String
}


struct TMDBErrorResponse: Decodable {
    let status_message: String
}
