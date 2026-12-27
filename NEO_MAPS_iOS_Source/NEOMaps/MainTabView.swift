import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            MapScreen()
                .tabItem { Label("Maps", systemImage: "map.fill") }

            WatchScreen()
                .tabItem { Label("Watch", systemImage: "applewatch") }

            TripsScreen()
                .tabItem { Label("Trips", systemImage: "point.topleft.down.to.point.bottomright.curvepath") }
        }
        .tint(.cyan)
    }
}
