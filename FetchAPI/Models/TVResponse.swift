//
//  TVResponse.swift
//  FetchAPI
//
//  Created by Muhamad Hilmi Firdaus on 12/08/25.
//

struct TVResponse: Decodable {
    let results: [TVData]
}


struct TVData: Decodable {
    let id: Int
    let name: String
    let overview: String
    let first_air_date: String
    let vote_average: Double
    let poster_path: String
}
