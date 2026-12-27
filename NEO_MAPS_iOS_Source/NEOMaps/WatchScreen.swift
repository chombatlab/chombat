import SwiftUI

struct WatchScreen: View {
    @StateObject private var ble = BluetoothManager()

    var body: some View {
        NavigationStack {
            List {
                Section("DM56 connection") {
                    Text(ble.status).font(.subheadline)
                    HStack {
                        Button("Scan") { ble.scan() }
                            .buttonStyle(.borderedProminent)
                        Button("Stop") { ble.stopScan() }
                            .buttonStyle(.bordered)
                    }
                    ForEach(ble.devices) { device in
                        Button {
                            ble.connect(id: device.id)
                        } label: {
                            VStack(alignment: .leading) {
                                Text(device.name).font(.headline)
                                Text("RSSI \(device.rssi) dBm • \(device.id.uuidString)")
                                    .font(.caption2).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                Section("Protocol diagnostics") {
                    Text("Connected device: \(ble.connectedName ?? "None")")
                    Text("Discovered entries: \(ble.discoveredCharacteristics.count)")
                    ForEach(Array(ble.discoveredCharacteristics.enumerated()), id: \.offset) { _, item in
                        Text(item).font(.system(.caption2, design: .monospaced))
                    }
                }
                Section("Navigation transfer") {
                    Text("Not enabled until the DM56 command protocol is identified.")
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Smartwatch")
        }
    }
}
