import Foundation
import Combine

final class WebSocketClient: ObservableObject {
    private var task: URLSessionWebSocketTask?
    private let session = URLSession(configuration: .default)

    func connect() {
        guard let url = URL(string: "ws://luma.local/ws") else { return }
        task = session.webSocketTask(with: url)
        task?.resume()
        listen()
    }

    func send(command: Command) {
        if task == nil { connect() }
        guard let data = try? JSONEncoder().encode(command) else { return }
        let message = URLSessionWebSocketTask.Message.data(data)
        task?.send(message) { error in
            if let error = error {
                print("WebSocket send error: \(error)")
            }
        }
    }

    private func listen() {
        task?.receive { [weak self] result in
            switch result {
            case .failure(let error):
                print("WebSocket error: \(error)")
            case .success(let message):
                switch message {
                case .data(let data):
                    if let response = try? JSONDecoder().decode(DeviceResponse.self, from: data) {
                        DispatchQueue.main.async {
                            NotificationCenter.default.post(name: .deviceResponse, object: response)
                        }
                    }
                default:
                    break
                }
            }
            self?.listen()
        }
    }
}

extension Notification.Name {
    static let deviceResponse = Notification.Name("deviceResponse")
}
