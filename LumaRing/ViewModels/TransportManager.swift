import Foundation
import Combine

final class TransportManager: ObservableObject {
    @Published var transport: TransportType = .ble
    private let bleManager = BLEManager()
    private let wifiManager = WiFiManager()

    func send(_ command: Command) {
        switch transport {
        case .ble:
            bleManager.send(command)
        case .wifi:
            wifiManager.send(command)
        }
    }

    func autoSelect(using proximity: Bool) {
        transport = proximity ? .ble : .wifi
    }
}
