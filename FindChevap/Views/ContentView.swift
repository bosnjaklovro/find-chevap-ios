import SwiftUI
import MapKit
import Combine

struct ContentView: View {
    var body: some View {
        TabView {
            MapSearchView(preselectedDish: nil)
                .tabItem {
                    Label("Map", systemImage: "map")
                }

            FavoritesView()
                .tabItem {
                    Label("Favorites", systemImage: "heart.fill")
                }

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.circle")
                }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(FavoritesManager())
}
