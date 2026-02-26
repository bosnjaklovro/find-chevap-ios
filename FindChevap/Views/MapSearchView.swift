import SwiftUI
import MapKit
import Combine

enum MapPin: Identifiable {
    case restaurant(Restaurant)
    case user(CLLocationCoordinate2D)

    var id: String {
        switch self {
        case .restaurant(let r): return r.id
        case .user: return "user-location"
        }
    }

    var coordinate: CLLocationCoordinate2D {
        switch self {
        case .restaurant(let r): return r.coordinate
        case .user(let coord): return coord
        }
    }
}


struct MapSearchView: View {
    @StateObject private var viewModel = RestaurantSearchViewModel()
    let preselectedDish: String?
    @EnvironmentObject var favorites: FavoritesManager
    @Environment(\.modelContext) private var modelContext
    @State private var recommended: [Restaurant] = []
    struct UserLocationPin: Identifiable {
        let id = "user-location"
        let coordinate: CLLocationCoordinate2D
    }

    var body: some View {
        NavigationStack {
            
            ScrollView {     // scroll so content is not cramped
                
                VStack(spacing: 12) {
                    

                    // grid reccomendations
                    if !recommended.isEmpty {
                        RecommendationCardGrid(restaurants: recommended) { restaurant in
                            viewModel.selectedRestaurant = restaurant
                        }
                        .padding(.horizontal)
                    }

                    // filter card
                    VStack(alignment: .leading, spacing: 10) {

                        // search
                        TextField("Search restaurants or dishes", text: $viewModel.searchText)
                            .textFieldStyle(.roundedBorder)

                        // dish
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(["ćevapi", "burek", "sarma"], id: \.self) { tag in
                                    FilterChip(
                                        title: tag.capitalized,
                                        isSelected: viewModel.selectedDishTags.contains(tag)
                                    ) {
                                        if viewModel.selectedDishTags.contains(tag) {
                                            viewModel.selectedDishTags.remove(tag)
                                        } else {
                                            viewModel.selectedDishTags.insert(tag)
                                        }
                                    }
                                }
                            }
                        }

                        // nearby toggle
                        HStack {
                            Text("Nearby only (≤ 5 km)")
                            Spacer()
                            Toggle("", isOn: $viewModel.showNearbyOnly)
                                .labelsHidden()
                        }

                    }
                    .padding()
                    .background(Color(.systemGroupedBackground))
                    .cornerRadius(16)
                    .padding(.horizontal)

                    // map
                    Map(
                        coordinateRegion: $viewModel.region,
                        annotationItems:
                            viewModel.filteredRestaurants.map { MapPin.restaurant($0) }
                            + [MapPin.user(viewModel.userCoordinate)]
                    ) { pin in

                        MapAnnotation(coordinate: pin.coordinate) {
                            switch pin {
                            case .restaurant(let restaurant):
                                Button {
                                    viewModel.selectedRestaurant = restaurant
                                } label: {
                                    Image(systemName: "mappin.circle.fill")
                                        .foregroundStyle(Color.accentColor)

                                        .font(.title)
                                        .symbolRenderingMode(.multicolor)
                                }

                            case .user:
                                Image(systemName: "location.fill")
                                    .foregroundColor(.blue)
                                    .font(.title)
                            }
                        }
                    }



                    .frame(height: 260)
                    .cornerRadius(16)
                    .padding(.horizontal)

                    // list
                    List(viewModel.filteredRestaurants) { restaurant in
                        Button {
                            viewModel.selectedRestaurant = restaurant
                        } label: {
                            RestaurantRowView(restaurant: restaurant)
                        }
                    }
                    // so that list doesn’t shrink to nothing
                    .frame(minHeight: 300)
                }
                .padding(.top, 8)
            }
            //.navigationTitle("FindChevap")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("FindChevap")
                        .font(.system(size: 28, weight: .semibold, design: .rounded))
                        .foregroundColor(.accentColor)
                }
            }

        }
        .sheet(item: $viewModel.selectedRestaurant) { restaurant in
            RestaurantDetailView(restaurant: restaurant)
                .environmentObject(favorites)
        }
        .onAppear {
            viewModel.seedDatabaseIfNeeded(context: modelContext)
            if let dish = preselectedDish {
                viewModel.selectedDishTags = [dish]
            }
            refreshRecommendations()
        }

        .onReceive(favorites.objectWillChange) { _ in refreshRecommendations() }
    }

    func refreshRecommendations() {
        let tags = favorites.profile.favoriteDishTags
        recommended = viewModel.recommendations(basedOn: tags)
    }
}

#Preview {
    MapSearchView(preselectedDish: nil)
        .environmentObject(FavoritesManager())
}
