import SwiftUI

struct RecommendationCardGrid: View {
    let restaurants: [Restaurant]
    let onSelect: (Restaurant) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recommended for You")
                .font(.headline)

            HStack(spacing: 12) {
                ForEach(restaurants.prefix(3)) { r in
                    Button {
                        onSelect(r)
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {

                            Text(r.name)
                                .font(.headline)
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)
                                .foregroundColor(.primary)

                            if let distance = r.distanceText {
                                Text(distance)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemGroupedBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
    }
}
