import SwiftUI

struct RecommendationCard: View {
    let restaurants: [Restaurant]
    // callback for tap
    let onSelect: (Restaurant) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recommended for You")
                .font(.headline)

            VStack(spacing: 12) {
                ForEach(restaurants) { r in
                    Button {
                        onSelect(r)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(r.name)
                                    .font(.headline)
                                    .foregroundColor(.primary)

                                if let distance = r.distanceText {
                                    Text(distance)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }

                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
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
