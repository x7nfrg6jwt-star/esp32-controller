import Foundation
import Combine
import CoreBluetooth

final class BLEManager: NSObject, CBCentralManagerDelegate, CBPeripheralDelegate {
    @Published var isConnected: Bool = false
    @Published var rssi: NSNumber = 0
    private var central: CBCentralManager!
    private var peripheral: CBPeripheral?
    private var txCharacteristic: CBCharacteristic?
    private var rxCharacteristic: CBCharacteristic?

    private let serviceUUID = CBUUID(string: "1234")
    private let txUUID = CBUUID(string: "1235")
    private let rxUUID = CBUUID(string: "1236")

    override init() {
        super.init()
        central = CBCentralManager(delegate: self, queue: .main)
    }

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if central.state == .poweredOn {
            central.scanForPeripherals(withServices: [serviceUUID])
        }
    }

    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi RSSI: NSNumber) {
        if let name = peripheral.name, name.contains("LUMARING") {
            self.peripheral = peripheral
            self.rssi = RSSI
            central.connect(peripheral)
            central.stopScan()
        }
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        peripheral.delegate = self
        isConnected = true
        peripheral.discoverServices([serviceUUID])
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        peripheral.services?.forEach { service in
            guard service.uuid == serviceUUID else { return }
            peripheral.discoverCharacteristics([txUUID, rxUUID], for: service)
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        service.characteristics?.forEach { characteristic in
            if characteristic.uuid == txUUID && characteristic.properties.contains(.writeWithoutResponse) {
                txCharacteristic = characteristic
            }
            if characteristic.uuid == rxUUID && characteristic.properties.contains(.notify) {
                rxCharacteristic = characteristic
                peripheral.setNotifyValue(true, for: characteristic)
            }
        }
    }

    func send(_ command: Command) {
        guard let txCharacteristic, let peripheral else { return }
        guard let data = try? JSONEncoder().encode(command) else { return }
        writeInChunks(data: data, characteristic: txCharacteristic, peripheral: peripheral)
    }

    private func writeInChunks(data: Data, characteristic: CBCharacteristic, peripheral: CBPeripheral) {
        let mtu = peripheral.maximumWriteValueLength(for: .withoutResponse)
        var offset = 0
        while offset < data.count {
            let chunkSize = min(mtu, data.count - offset)
            let chunk = data.subdata(in: offset..<(offset + chunkSize))
            peripheral.writeValue(chunk, for: characteristic, type: .withoutResponse)
            offset += chunkSize
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        guard error == nil, characteristic.uuid == rxUUID, let data = characteristic.value else { return }
        if let response = try? JSONDecoder().decode(DeviceResponse.self, from: data) {
            DispatchQueue.main.async {
                NotificationCenter.default.post(name: .deviceResponse, object: response)
            }
        }
    }

    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        isConnected = false
        txCharacteristic = nil
        rxCharacteristic = nil
        central.scanForPeripherals(withServices: [serviceUUID])
    }
}
