import SwiftUI
import MapKit
import CoreLocation

@MainActor
final class MapViewModel: ObservableObject {
    @Published var camera: MapCameraPosition = .automatic
    @Published var destination = ""
    @Published var route: MKRoute?
    @Published var destinationName = ""
    @Published var message = "Waiting for GPS…"
    let gps = GPSManager()

    func searchAndRoute() async {
        guard let current = gps.location else {
            message = "Wait for GPS location, then search again."
            return
        }
        let query = destination.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else {
            message = "Enter a destination."
            return
        }

        do {
            let request = MKLocalSearch.Request()
            request.naturalLanguageQuery = query
            request.region = MKCoordinateRegion(
                center: current.coordinate,
                latitudinalMeters: 30_000,
                longitudinalMeters: 30_000
            )
            let results = try await MKLocalSearch(request: request).start()
            guard let place = results.mapItems.first else {
                message = "Destination not found."
                return
            }

            let directionsRequest = MKDirections.Request()
            directionsRequest.source = MKMapItem(placemark: MKPlacemark(coordinate: current.coordinate))
            directionsRequest.destination = place
            directionsRequest.transportType = .automobile

            let response = try await MKDirections(request: directionsRequest).calculate()
            guard let first = response.routes.first else {
                message = "No route found."
                return
            }
            route = first
            destinationName = place.name ?? query
            camera = .rect(first.polyline.boundingMapRect)
            message = String(
    format: "%.1f km • %d min",
    first.distance / 1000,
    Int(first.expectedTravelTime / 60)
)
        } catch {
            message = "Route error: \(error.localizedDescription)"
        }
    }
}

struct MapScreen: View {
    @StateObject private var model = MapViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading) {
                        Text("NEO MAPS").font(.title.bold())
                        Text("SMARTWATCH COMPANION").font(.caption2).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Label(model.gps.location == nil ? "GPS WAIT" : "GPS ACTIVE",
                          systemImage: "location.fill")
                        .font(.caption.bold())
                        .foregroundStyle(model.gps.location == nil ? .orange : .green)
                }
                .padding(.horizontal)

                Map(position: $model.camera) {
                    UserAnnotation()
                    if let route = model.route {
                        MapPolyline(route.polyline).stroke(.cyan, lineWidth: 6)
                    }
                }
                .mapControls {
                    MapUserLocationButton()
                    MapCompass()
                    MapScaleView()
                }
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .padding(.horizontal)

                HStack {
                    TextField("Search destination", text: $model.destination)
                        .textFieldStyle(.roundedBorder)
                        .submitLabel(.search)
                        .onSubmit { Task { await model.searchAndRoute() } }
                    Button {
                        Task { await model.searchAndRoute() }
                    } label: {
                        Image(systemName: "magnifyingglass")
                            .font(.headline)
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(.horizontal)

                HStack {
                    Button("Start GPS") { model.gps.start() }
                        .buttonStyle(.borderedProminent)
                    Button("Stop GPS") { model.gps.stop() }
                        .buttonStyle(.bordered)
                    Spacer()
                    Text("\(model.gps.speedKmh, specifier: "%.0f") km/h")
                        .font(.headline.monospacedDigit())
                }
                .padding(.horizontal)

                Text(model.message)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.bottom, 8)
            }
            .navigationBarHidden(true)
            .onAppear {
                model.gps.requestPermission()
                model.gps.start()
            }
        }
    }
}
