//
//  PersistenceModels.swift
//  FindChevap
//
//  Created by Lovro Bošnjak on 07.12.2025..
//

import Foundation
import SwiftData

// MARK: - Stored Restaurant (Seed and MapKit)
@Model
class StoredRestaurant {
    @Attribute(.unique) var id: String
    var name: String
    var category: String?
    var tags: [String]
    var address: String
    var city: String?
    var latitude: Double
    var longitude: Double
    var phone: String?
    var website: String?
    var source: String

    init(
        id: String,
        name: String,
        category: String?,
        tags: [String],
        address: String,
        city: String?,
        latitude: Double,
        longitude: Double,
        phone: String?,
        website: String?,
        source: String
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.tags = tags
        self.address = address
        self.city = city
        self.latitude = latitude
        self.longitude = longitude
        self.phone = phone
        self.website = website
        self.source = source
    }
}

@Model
class Review {
    var rating: Int
    var comment: String
    var date: Date

    @Relationship var restaurant: StoredRestaurant

    init(rating: Int, comment: String, restaurant: StoredRestaurant) {
        self.rating = rating
        self.comment = comment
        self.restaurant = restaurant
        self.date = Date()
    }
}

// MARK: favorite
@Model
class Favorite {
    var restaurantID: String
    var addedAt: Date

    init(restaurantID: String) {
        self.restaurantID = restaurantID
        self.addedAt = Date()
    }
}

// MARK: user preferences
@Model
class UserPreferences {
    var displayName: String
    var favoriteDishTags: [String]

    init(displayName: String = "User", favoriteDishTags: [String] = []) {
        self.displayName = displayName
        self.favoriteDishTags = favoriteDishTags
    }
}
