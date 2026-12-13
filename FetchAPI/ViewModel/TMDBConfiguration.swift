import Foundation

enum TMDBConfiguration {
    static var apiKey: String? {
        guard let value = Bundle.main.object(forInfoDictionaryKey: "TMDB_API_KEY") as? String,
              !value.isEmpty,
              !value.contains("$(") else {
            return nil
        }
        return value
    }
}
