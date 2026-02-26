import Foundation
import MapKit
import CoreLocation

struct Restaurant: Identifiable, Equatable, Codable {
    let id: String
    let name: String
    let category: String?
    let tags: [String]
    let address: String
    let city: String?
    let latitude: Double
    let longitude: Double
    let phone: String?
    let website: String?
    let source: String
    var distanceMeters: CLLocationDistance?

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var distanceText: String? {
        guard let distanceMeters else { return nil }
        let km = distanceMeters / 1000.0
        return String(format: "%.1f km away", km)
    }

    func isSamePlace(as other: Restaurant) -> Bool {
        name.lowercased() == other.name.lowercased()
        && address.lowercased() == other.address.lowercased()
    }

    var displayCategory: String {
        guard let category else { return "Restaurant" }

        switch category {
        case "MKPOICategoryRestaurant":
            return "Restaurant"
        case "MKPOICategoryCafe":
            return "Café"
        case "MKPOICategoryBakery":
            return "Bakery"
        case "MKPOICategoryNightlife":
            return "Bar / Nightlife"
        case "MKPOICategoryFastFood":
            return "Fast Food"
        default:
            return category
                .replacingOccurrences(of: "MKPOICategory", with: "")
                .replacingOccurrences(of: "_", with: " ")
        }
    }

    static func from(mapItem: MKMapItem, centerLocation: CLLocation) -> Restaurant {
        let placemark = mapItem.placemark
        let coord = placemark.coordinate

        let addressParts = [
            placemark.thoroughfare,
            placemark.subThoroughfare,
            placemark.locality
        ].compactMap { $0 }

        let address = addressParts.joined(separator: " ")

        let distance = centerLocation.distance(
            from: CLLocation(latitude: coord.latitude, longitude: coord.longitude)
        )

        return Restaurant(
            id: mapItem.name ?? UUID().uuidString,
            name: mapItem.name ?? "Unknown",
            category: mapItem.pointOfInterestCategory?.rawValue,
            tags: [],
            address: address,
            city: placemark.locality,
            latitude: coord.latitude,
            longitude: coord.longitude,
            phone: mapItem.phoneNumber,
            website: mapItem.url?.absoluteString,
            source: "Apple Maps",
            distanceMeters: distance
        )
    }
}

// MARK: - Seed JSON model
struct RestaurantSeed: Codable {
    let id: String?
    let name: String?
    let category: String?
    let tags: [String]?
    let address: String?
    let city: String?
    let latitude: Double
    let longitude: Double
    let phone: String?
    let website: String?
}
