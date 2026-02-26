import SwiftUI
import MapKit

struct RestaurantDetailView: View {
    let restaurant: Restaurant
    @EnvironmentObject var favorites: FavoritesManager


    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {

                Map(
                    coordinateRegion: .constant(
                        MKCoordinateRegion(
                            center: restaurant.coordinate,
                            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                        )
                    ),
                    annotationItems: [restaurant]
                ) { place in
                    MapMarker(coordinate: place.coordinate)
                }
                .frame(height: 200)
                .clipShape(RoundedRectangle(cornerRadius: 12))

                Text(restaurant.name)
                    .font(.largeTitle)
                    .bold()
                
                Button {
                    favorites.toggleFavorite(restaurant)
                } label: {
                    HStack {
                        Image(systemName: favorites.isFavorite(restaurant) ? "heart.fill" : "heart")
                            .foregroundStyle(.red)
                        Text(favorites.isFavorite(restaurant) ? "Remove Favorite" : "Add to Favorites")
                    }
                }
                .buttonStyle(.borderedProminent)


                if let category = restaurant.category, !category.isEmpty {
                    Text(category)
                        .font(.headline)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Label(restaurant.address, systemImage: "mappin.and.ellipse")
                    if let city = restaurant.city {
                        Text(city)
                            .font(.subheadline)
                    }
                    if let distance = restaurant.distanceText {
                        Label(distance, systemImage: "location")
                    }
                }

                Divider()

                VStack(alignment: .leading, spacing: 8) {
                    if let phone = restaurant.phone, !phone.isEmpty {
                        Label(phone, systemImage: "phone")
                    } else {
                        Label("Phone not provided", systemImage: "phone.slash")
                            .foregroundStyle(.secondary)
                    }

                    if let website = restaurant.website,
                       !website.isEmpty,
                       let url = URL(string: website) {
                        Link(destination: url) {
                            Label("Open website", systemImage: "safari")
                        }
                    } else {
                        Label("Website not provided", systemImage: "safari")
                            .foregroundStyle(.secondary)
                    }

                    Label("Open status: not provided", systemImage: "clock")
                        .foregroundStyle(.secondary) // placeholder
                }

                Spacer()
            }
            .padding()
        }
    }
}
