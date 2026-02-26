import Foundation
import Combine
import SwiftData

final class FavoritesManager: ObservableObject {
    @Published private(set) var favorites: [Restaurant] = []
    @Published var profile: UserProfile

    private let favoritesKey = "favorites_list"
    private let profileKey = "user_profile"

    init() {
        self.favorites = Self.loadFavorites(key: favoritesKey)
        self.profile = Self.loadProfile(key: profileKey)
    }

    // MARK: profile

    func updateDisplayName(_ name: String) {
        profile.displayName = name
        saveProfile()
    }

    func updateFavoriteTags(_ tags: [String]) {
        profile.favoriteDishTags = tags
        saveProfile()
    }

    private func saveProfile() {
        if let data = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(data, forKey: profileKey)
        }
    }

    private static func loadProfile(key: String) -> UserProfile {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode(UserProfile.self, from: data) {
            return decoded
        }

        // Default profile
        return UserProfile(
            displayName: "User",
            favoriteDishTags: []
        )
    }

    // MARK: favorites

    func toggleFavorite(_ restaurant: Restaurant) {
        if favorites.contains(where: { $0.id == restaurant.id }) {
            remove(restaurant)
        } else {
            add(restaurant)
        }
    }
    
    func loadUserPreferences(context: ModelContext) -> UserPreferences {
        let descriptor = FetchDescriptor<UserPreferences>()
        if let existing = try? context.fetch(descriptor).first {
            return existing
        }

        let prefs = UserPreferences()
        context.insert(prefs)
        return prefs
    }

    

    func isFavorite(_ restaurant: Restaurant) -> Bool {
        favorites.contains(where: { $0.id == restaurant.id })
    }

    private func add(_ restaurant: Restaurant) {
        favorites.append(restaurant)
        saveFavorites()
    }

    private func remove(_ restaurant: Restaurant) {
        favorites.removeAll { $0.id == restaurant.id }
        saveFavorites()
    }

    private func saveFavorites() {
        if let data = try? JSONEncoder().encode(favorites) {
            UserDefaults.standard.set(data, forKey: favoritesKey)
        }
    }

    private static func loadFavorites(key: String) -> [Restaurant] {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([Restaurant].self, from: data) {
            return decoded
        }
        return []
    }
}
