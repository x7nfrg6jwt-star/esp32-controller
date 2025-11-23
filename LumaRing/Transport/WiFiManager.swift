import Foundation
import Combine

final class WiFiManager {
    let client = WebSocketClient()

    func send(_ command: Command) {
        client.send(command: command)
    }

    func connect() {
        client.connect()
    }
}
