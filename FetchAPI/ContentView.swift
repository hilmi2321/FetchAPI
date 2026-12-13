//
//  ContentView.swift
//  FetchAPI
//
//  Created by Muhamad Hilmi Firdaus on 09/08/25.
//

import SwiftUI

struct ContentView: View {
    
    var body: some View {
        TabView{
            MoviesList()
                .tabItem{
                    Image(systemName: "film.stack")
                    Text("Film")
     
                }
            TVList()
                .tabItem{
                    Image(systemName: "tv")
                    Text("TV")
                }
            FavoritesView()
                .tabItem {
                    Image(systemName: "heart.fill")
                    Text("Favorite")
                }
            
        }
    }
}

