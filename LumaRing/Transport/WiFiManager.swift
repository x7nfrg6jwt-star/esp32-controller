import Foundation
import Combine

final class WiFiManager {
    private let client = WebSocketClient()

    func send(_ command: Command) {
        client.send(command: command)
    }
}
