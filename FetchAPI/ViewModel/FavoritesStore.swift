import SwiftUI

@MainActor
final class FavoritesStore: ObservableObject {
    static let shared = FavoritesStore()
    @Published private(set) var movieIDs: Set<Int>
    @Published private(set) var tvIDs: Set<Int>
    private init() {
        movieIDs = Set(UserDefaults.standard.array(forKey: "favoriteMovieIDs") as? [Int] ?? [])
        tvIDs = Set(UserDefaults.standard.array(forKey: "favoriteTVIDs") as? [Int] ?? [])
    }
    func containsMovie(_ id: Int) -> Bool { movieIDs.contains(id) }
    func containsTV(_ id: Int) -> Bool { tvIDs.contains(id) }
    func toggleMovie(_ id: Int) {
        if !movieIDs.insert(id).inserted { movieIDs.remove(id) }
        UserDefaults.standard.set(Array(movieIDs), forKey: "favoriteMovieIDs")
    }
    func toggleTV(_ id: Int) {
        if !tvIDs.insert(id).inserted { tvIDs.remove(id) }
        UserDefaults.standard.set(Array(tvIDs), forKey: "favoriteTVIDs")
    }
}
