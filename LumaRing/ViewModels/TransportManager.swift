import Foundation
import Combine

final class TransportManager: ObservableObject {
    @Published var transport: TransportType = .ble
    @Published var isConnected: Bool = false
    @Published var lastRSSI: NSNumber = 0
    private let bleManager = BLEManager()
    private let wifiManager = WiFiManager()
    private var cancellables: Set<AnyCancellable> = []

    init() {
        bleManager.$isConnected
            .combineLatest(bleManager.$rssi)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] connected, rssi in
                self?.lastRSSI = rssi
                self?.isConnected = connected
                if connected { self?.transport = .ble }
            }
            .store(in: &cancellables)

        wifiManager.client.$isConnected
            .receive(on: DispatchQueue.main)
            .sink { [weak self] connected in
                if connected { self?.transport = .wifi }
            }
            .store(in: &cancellables)
    }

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
        if transport == .wifi {
            wifiManager.connect()
        }
    }
}
