import SwiftUI

struct ContentView: View {
    @StateObject private var tracker = HeadTracker()
    @AppStorage("host") private var host = "192.168.1.100"
    @AppStorage("port") private var port = "4242"

    var body: some View {
        NavigationStack {
            Form {
                Section("PC con OpenTrack") {
                    TextField("IP de la PC", text: $host)
                        .keyboardType(.decimalPad)
                    TextField("Puerto", text: $port)
                        .keyboardType(.numberPad)
                }
                Section("Cabeza (grados)") {
                    row("Yaw", tracker.yaw)
                    row("Pitch", tracker.pitch)
                    row("Roll", tracker.roll)
                    Text("Paquetes: \(tracker.packetsSent)").foregroundStyle(.secondary)
                    Text(tracker.status).font(.footnote)
                }
                Section {
                    Button(tracker.running ? "Detener" : "Iniciar") {
                        if tracker.running { tracker.stop() }
                        else { tracker.start(host: host, port: UInt16(port) ?? 4242) }
                    }
                    Button("Recentrar") { tracker.recenter() }
                        .disabled(!tracker.running)
                }
            }
            .navigationTitle("AirTrack")
        }
        // Mantener la pantalla encendida mientras se juega
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
    }

    private func row(_ name: String, _ v: Double) -> some View {
        HStack { Text(name); Spacer(); Text(String(format: "%7.1f°", v)).monospacedDigit() }
    }
}
