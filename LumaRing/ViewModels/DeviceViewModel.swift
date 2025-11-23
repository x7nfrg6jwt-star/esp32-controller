import SwiftUI
import Combine

final class DeviceViewModel: ObservableObject {
    @Published var deviceName: String = "LumaRing"
    @Published var transportManager: TransportManager = TransportManager()
    @Published var showDeviceSheet: Bool = false
    @Published var isConnected: Bool = true

    func toggleSheet() {
        showDeviceSheet.toggle()
    }
}
