import SwiftUI

struct FavoritesView: View {
    @EnvironmentObject var favorites: FavoritesManager

    var body: some View {
        NavigationStack {
            List {
                ForEach(favorites.favorites) { restaurant in
                    NavigationLink {
                        RestaurantDetailView(restaurant: restaurant)
                    } label: {
                        RestaurantRowView(restaurant: restaurant)
                    }
                }
            }
            .navigationTitle("Favorites")
        }
    }
}
