import SwiftUI
import Combine

final class DeviceViewModel: ObservableObject {
    @Published var deviceName: String = "LumaRing"
    let transportManager: TransportManager = TransportManager()
    @Published var showDeviceSheet: Bool = false
    @Published var isConnected: Bool = true
    private var cancellables: Set<AnyCancellable> = []

    init() {
        transportManager.$isConnected
            .receive(on: DispatchQueue.main)
            .assign(to: &self.$isConnected)
    }

    func toggleSheet() {
        showDeviceSheet.toggle()
    }
}
