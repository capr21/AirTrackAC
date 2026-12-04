import Foundation
import CoreMotion
import Network

/// Lee la orientación de la cabeza desde los AirPods (CMHeadphoneMotionManager)
/// y la envía a OpenTrack con el protocolo "UDP over network":
/// 6 doubles little-endian -> x, y, z (cm), yaw, pitch, roll (grados).
final class HeadTracker: ObservableObject {
    @Published var yaw = 0.0
    @Published var pitch = 0.0
    @Published var roll = 0.0
    @Published var status = "Detenido"
    @Published var packetsSent = 0
    @Published var running = false

    private let motion = CMHeadphoneMotionManager()
    private var connection: NWConnection?
    private let queue = OperationQueue()

    // Offset para recentrar (se resta a la lectura actual)
    private var zeroYaw = 0.0, zeroPitch = 0.0, zeroRoll = 0.0
    private var rawYaw = 0.0, rawPitch = 0.0, rawRoll = 0.0

    func start(host: String, port: UInt16) {
        guard motion.isDeviceMotionAvailable else {
            status = "Este iPhone no soporta movimiento de audífonos"
            return
        }
        connection?.cancel()
        let conn = NWConnection(host: NWEndpoint.Host(host),
                                port: NWEndpoint.Port(rawValue: port)!,
                                using: .udp)
        conn.start(queue: .global(qos: .userInteractive))
        connection = conn

        status = "Esperando AirPods… (póntelos)"
        running = true
        queue.maxConcurrentOperationCount = 1
        motion.startDeviceMotionUpdates(to: queue) { [weak self] data, error in
            guard let self else { return }
            if let error {
                DispatchQueue.main.async { self.status = "Error: \(error.localizedDescription)" }
                return
            }
            guard let att = data?.attitude else { return }
            let r2d = 180.0 / .pi
            self.rawYaw = att.yaw * r2d
            self.rawPitch = att.pitch * r2d
            self.rawRoll = att.roll * r2d

            let y = Self.wrap(self.rawYaw - self.zeroYaw)
            let p = self.rawPitch - self.zeroPitch
            let r = Self.wrap(self.rawRoll - self.zeroRoll)
            self.send(yaw: y, pitch: p, roll: r)

            DispatchQueue.main.async {
                self.yaw = y; self.pitch = p; self.roll = r
                self.packetsSent += 1
                self.status = "Enviando a \(host):\(port)"
            }
        }
    }

    func stop() {
        motion.stopDeviceMotionUpdates()
        connection?.cancel()
        connection = nil
        running = false
        status = "Detenido"
    }

    func recenter() {
        zeroYaw = rawYaw; zeroPitch = rawPitch; zeroRoll = rawRoll
    }

    private func send(yaw: Double, pitch: Double, roll: Double) {
        var values: [Double] = [0, 0, 0, yaw, pitch, roll]
        let data = values.withUnsafeMutableBytes { Data($0) } // iOS es little-endian
        connection?.send(content: data, completion: .contentProcessed { _ in })
    }

    private static func wrap(_ a: Double) -> Double {
        var x = a
        while x > 180 { x -= 360 }
        while x < -180 { x += 360 }
        return x
    }
}
