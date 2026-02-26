//
//  FindChevapApp.swift
//  FindChevap
//
//  Created by Lovro Bošnjak on 03.12.2025..
//

import SwiftUI
import SwiftData

@main
struct FindChevapApp: App {

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(FavoritesManager())
        }

        .modelContainer(for: [
            StoredRestaurant.self,
            Review.self,
            Favorite.self,
            UserPreferences.self
        ])
    }
}
