import SwiftUI

struct DeviceSheetView: View {
    @EnvironmentObject private var deviceViewModel: DeviceViewModel

    var body: some View {
        VStack(spacing: 16) {
            Text("Devices")
                .font(.title.bold())
            HStack {
                VStack(alignment: .leading) {
                    Text(deviceViewModel.deviceName)
                        .font(.headline)
                    Text(deviceViewModel.isConnected ? "Connected" : "Disconnected")
                        .font(.caption)
                        .foregroundColor(.green)
                }
                Spacer()
                Text(deviceViewModel.transportManager.transport.rawValue)
                    .font(.caption)
                    .padding(8)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(10)
            }
            Spacer()
        }
        .padding()
    }
}
