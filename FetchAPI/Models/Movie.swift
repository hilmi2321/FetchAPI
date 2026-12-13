//
//  Movie.swift
//  FetchAPI
//
//  Created by Muhamad Hilmi Firdaus on 10/08/25.
//

import Foundation

struct Movie: Identifiable {
    let id: Int
    let title: String
    let overview: String
    let release_date: String
    let vote_average: Double
    let posterPath: String
}
