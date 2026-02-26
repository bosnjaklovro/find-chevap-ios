import Foundation
import MapKit
import CoreLocation
import Combine
import SwiftData

final class RestaurantSearchViewModel: ObservableObject {

    @Published var restaurants: [Restaurant] = []
    @Published var region: MKCoordinateRegion
    @Published var selectedRestaurant: Restaurant?

    // MARK: - Search and Filters
    @Published var searchText: String = ""
    @Published var selectedDishTags: Set<String> = []
    @Published var showNearbyOnly: Bool = false
    @Published var selectedCity: String? = nil

    private let center: CLLocationCoordinate2D
    private let searchKeywords = ["cevapi", "burek", "bosnian restaurant"]
    
    // Simulated location (Sarajevo)
    private let userLocation = CLLocation(
        latitude: 43.8563,
        longitude: 18.4131
    )

    let userCoordinate = CLLocationCoordinate2D(
        latitude: 43.8563,
        longitude: 18.4131
    )


    // MARK: init
    init() {
        let initialCenter = CLLocationCoordinate2D(latitude: 43.8563, longitude: 18.4131)
        self.center = userLocation.coordinate
        self.region = MKCoordinateRegion(
            center: initialCenter,
            span: MKCoordinateSpan(latitudeDelta: 0.15, longitudeDelta: 0.15)
        )


        loadSeedRestaurants()
        runSearches()
    }

    // MARK: - Seed json
    private func loadSeedRestaurants() {
        guard let url = Bundle.main.url(
            forResource: "bosnian_restaurants",
            withExtension: "json"
        ) else {
            print("Seed JSON not found")
            return
        }

        do {
            let data = try Data(contentsOf: url)
            let seeds = try JSONDecoder().decode([RestaurantSeed].self, from: data)

            let centerLocation = userLocation


            let converted = seeds.map { seed -> Restaurant in
                let distance = centerLocation.distance(
                    from: CLLocation(
                        latitude: seed.latitude,
                        longitude: seed.longitude
                    )
                )

                return Restaurant(
                    id: seed.id ?? UUID().uuidString,
                    name: seed.name ?? "Unknown",
                    category: seed.category,
                    tags: seed.tags ?? [],
                    address: seed.address ?? "",
                    city: seed.city,
                    latitude: seed.latitude,
                    longitude: seed.longitude,
                    phone: seed.phone,
                    website: seed.website,
                    source: "Seed JSON",
                    distanceMeters: distance
                )

            }

            restaurants = converted
        } catch {
            print("Failed to load/decode seed JSON:", error)
        }
    }

    // MARK: Filtered results
    var filteredRestaurants: [Restaurant] {
        var result = restaurants

        // Text search (name + category)
        if !searchText.trimmingCharacters(in: .whitespaces).isEmpty {
            let query = searchText.lowercased()
            result = result.filter {
                $0.name.lowercased().contains(query) ||
                ($0.category?.lowercased().contains(query) ?? false)
            }
        }

        // Dish tag filters
        if !selectedDishTags.isEmpty {
            result = result.filter { restaurant in
                let restaurantTags = restaurant.tags.map { normalize($0) }
                let selectedTags = selectedDishTags.map { normalize($0) }

                // Check tags
                let tagMatch = !Set(restaurantTags)
                    .intersection(selectedTags)
                    .isEmpty

                if tagMatch { return true }

                // fallback: name category matching
                let name = normalize(restaurant.name)
                let category = normalize(restaurant.category ?? "")

                return selectedTags.contains { tag in
                    name.contains(tag) || category.contains(tag)
                }
            }
        }




        // Nearby only (under or equal 5km)
        if showNearbyOnly {
            result = result.filter {
                ($0.distanceMeters ?? .infinity) <= 5_000
            }
        }

        // City filter (optional / future ready)
        if let city = selectedCity {
            result = result.filter {
                $0.city?.lowercased() == city.lowercased()
            }
        }

        return result
    }

    // MARK: mkocalSsearch
    func runSearches() {
        let centerLocation = CLLocation(latitude: center.latitude, longitude: center.longitude)

        for keyword in searchKeywords {
            let request = MKLocalSearch.Request()
            request.naturalLanguageQuery = keyword
            request.region = region

            MKLocalSearch(request: request).start { [weak self] response, error in
                guard let self, let response, error == nil else { return }

                DispatchQueue.main.async {
                    var current = self.restaurants

                    for item in response.mapItems {
                        let restaurant = Restaurant.from(
                            mapItem: item,
                            centerLocation: centerLocation
                        )

                        if !current.contains(where: {
                            $0.isSamePlace(as: restaurant)
                        }) {
                            current.append(restaurant)
                        }
                    }

                    self.restaurants = current.sorted {
                        ($0.distanceMeters ?? .greatestFiniteMagnitude) <
                        ($1.distanceMeters ?? .greatestFiniteMagnitude)
                    }
                }
            }
        }
    }

    func seedDatabaseIfNeeded(context: ModelContext) {

        let descriptor = FetchDescriptor<StoredRestaurant>()
        let existing = (try? context.fetch(descriptor)) ?? []

        if !existing.isEmpty {
            return
        }

        guard let url = Bundle.main.url(
            forResource: "bosnian_restaurants",
            withExtension: "json"
        ) else { return }

        do {
            let data = try Data(contentsOf: url)
            let seeds = try JSONDecoder().decode([RestaurantSeed].self, from: data)

            for seed in seeds {
                let stored = StoredRestaurant(
                    id: seed.id ?? UUID().uuidString,
                    name: seed.name ?? "Unknown",
                    category: seed.category,
                    tags: seed.tags ?? [],
                    address: seed.address ?? "",
                    city: seed.city,
                    latitude: seed.latitude,
                    longitude: seed.longitude,
                    phone: seed.phone,
                    website: seed.website,
                    source: "Seed JSON"
                )
                context.insert(stored)
            }

        } catch {
            print("Seeding error:", error)
        }
    }

    private func normalize(_ text: String) -> String {
        text
            .lowercased()
            .folding(options: .diacriticInsensitive, locale: .current)
    }

    
    // MARK: Recommendations
    func recommendations(basedOn tags: [String]) -> [Restaurant] {
        if !tags.isEmpty {
            let scored = restaurants.map { restaurant -> (Restaurant, Int) in
                var score = 0
                let name = restaurant.name.lowercased()
                let category = restaurant.category?.lowercased() ?? ""

                for tag in tags.map({ $0.lowercased() }) {
                    if name.contains(tag) { score += 3 }
                    if category.contains(tag) { score += 2 }
                    if restaurant.source == "Seed JSON" { score += 1 }

                    if name.folding(options: .diacriticInsensitive, locale: .current)
                        .contains(tag.folding(options: .diacriticInsensitive, locale: .current)) {
                        score += 2
                    }
                }
                return (restaurant, score)
            }

            let matches = scored
                .filter { $0.1 > 0 }
                .sorted {
                    $0.1 != $1.1
                    ? $0.1 > $1.1
                    : ($0.0.distanceMeters ?? .infinity) <
                      ($1.0.distanceMeters ?? .infinity)
                }
                .map { $0.0 }

            if !matches.isEmpty {
                return Array(matches.prefix(3))
            }
        }

        return Array(
            restaurants
                .sorted {
                    ($0.distanceMeters ?? .infinity) <
                    ($1.distanceMeters ?? .infinity)
                }
                .prefix(3)
        )
    }
}
