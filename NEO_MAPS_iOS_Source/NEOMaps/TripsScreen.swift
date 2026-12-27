import SwiftUI

struct TripsScreen: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView(
                "No saved trips yet",
                systemImage: "map",
                description: Text("Trip recording and history will be added after the GPS prototype is validated.")
            )
            .navigationTitle("Trips")
        }
    }
}
