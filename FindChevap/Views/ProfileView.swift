import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var favorites: FavoritesManager

    @State private var editableName: String = ""
    @State private var editableTags: [String] = []
    @State private var newTag: String = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {

                    // MARK: display Name
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Display Name")
                            .font(.headline)

                        TextField("Your name", text: $editableName)
                            .textFieldStyle(.roundedBorder)
                            .onChange(of: editableName) { value in
                                favorites.updateDisplayName(value)
                            }
                    }

                    // MARK: Tags Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Favorite Dish Tags")
                            .font(.headline)

                        // Display tags
                        FlowLayout(tags: editableTags) { tag in
                            HStack(spacing: 6) {
                                Text(tag)
                                Image(systemName: "xmark.circle.fill")
                                    .onTapGesture {
                                        editableTags.removeAll { $0 == tag }
                                        favorites.updateFavoriteTags(editableTags)
                                    }
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.gray.opacity(0.2))
                            .cornerRadius(12)
                        }

                        // Add Tag Input
                        HStack {
                            TextField("Add tag", text: $newTag)
                                .textFieldStyle(.roundedBorder)

                            Button("Add") {
                                let cleaned = newTag.trimmingCharacters(in: .whitespacesAndNewlines)
                                guard !cleaned.isEmpty else { return }

                                editableTags.append(cleaned)
                                favorites.updateFavoriteTags(editableTags)
                                newTag = ""
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }

                    // MARK: Dish info
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Dish Info")
                            .font(.headline)

                        DishCard(
                            title: "Ćevapi",
                            subtitle: "Grilled minced meat specialty",
                            dishKey: "cevapi"
                        )

                        DishCard(
                            title: "Burek",
                            subtitle: "Flaky meat-filled pastry",
                            dishKey: "burek"
                        )

                        DishCard(
                            title: "Sarma",
                            subtitle: "Stuffed cabbage rolls",
                            dishKey: "sarma"
                        )
                    }

                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Profile")
            .onAppear {
                editableName = favorites.profile.displayName
                editableTags = favorites.profile.favoriteDishTags
            }
        }
    }
}

// MARK: Dish card helper view

struct DishCard: View {
    let title: String
    let subtitle: String
    let dishKey: String

    var body: some View {
        NavigationLink {
            DishInfoView(dish: dishKey)
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)

                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(.systemGray6))
            )
        }
        .buttonStyle(.plain)
    }
}
