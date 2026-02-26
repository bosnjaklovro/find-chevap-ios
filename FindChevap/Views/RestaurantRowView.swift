import SwiftUI

struct RestaurantRowView: View {
    let restaurant: Restaurant

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(restaurant.name)
                    .font(.headline)

                Spacer()

                Text(restaurant.source)
                    .font(.caption2)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(.gray.opacity(0.2)))
            }

            Text(restaurant.displayCategory)
                .font(.subheadline)
                .foregroundStyle(.secondary)


            Text(restaurant.address)
                .font(.subheadline)

            HStack(spacing: 8) {
                if let city = restaurant.city {
                    Label(city, systemImage: "mappin.and.ellipse")
                }
                if let distance = restaurant.distanceText {
                    Label(distance, systemImage: "location")
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}
