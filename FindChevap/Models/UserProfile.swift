import Foundation

class UserProfile: Codable {
    var displayName: String
    var favoriteDishTags: [String]

    init(displayName: String, favoriteDishTags: [String]) {
        self.displayName = displayName
        self.favoriteDishTags = favoriteDishTags
    }
}
