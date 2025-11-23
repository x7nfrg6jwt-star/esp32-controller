import Foundation
import Combine

final class WebSocketClient: ObservableObject {
    private var task: URLSessionWebSocketTask?
    private let session = URLSession(configuration: .default)
    @Published var isConnected: Bool = false
    @Published var lastError: Error?
    private var cancellables: Set<AnyCancellable> = []
    private var pingTimer: AnyCancellable?
    private var retryAttempts = 0

    func connect() {
        guard let url = URL(string: "ws://luma.local/ws") else { return }
        task = session.webSocketTask(with: url)
        task?.resume()
        isConnected = true
        schedulePing()
        listen()
    }

    func send(command: Command) {
        if task == nil { connect() }
        guard let data = try? JSONEncoder().encode(command) else { return }
        let message = URLSessionWebSocketTask.Message.data(data)
        task?.send(message) { error in
            if let error = error {
                print("WebSocket send error: \(error)")
                self.lastError = error
                self.retry()
            }
        }
    }

    private func listen() {
        task?.receive { [weak self] result in
            switch result {
            case .failure(let error):
                print("WebSocket error: \(error)")
                self?.lastError = error
                self?.isConnected = false
                self?.retry()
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

    private func schedulePing() {
        pingTimer?.cancel()
        pingTimer = Timer.publish(every: 15, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.task?.sendPing { error in
                    if let error = error {
                        self?.lastError = error
                        self?.isConnected = false
                        self?.retry()
                    }
                }
            }
    }

    private func retry() {
        task?.cancel()
        let delay = min(pow(2.0, Double(retryAttempts)), 30)
        retryAttempts += 1
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            self?.connect()
        }
    }
}

extension Notification.Name {
    static let deviceResponse = Notification.Name("deviceResponse")
}
