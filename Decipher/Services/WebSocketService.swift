import Foundation

class WebSocketService {
    private var webSocketTask: URLSessionWebSocketTask?
    private let session = URLSession.shared

    var isConnected = false
    var onVerdictReceived: ((ClaimCheck) -> Void)?

    func connect(url: URL) {
        webSocketTask = session.webSocketTask(with: url)
        webSocketTask?.resume()
        isConnected = true
        receiveMessage()
    }

    func sendCheck(text: String, user: String) {
        let message: [String: String] = ["type": "check", "text": text, "user": user]
        guard let data = try? JSONSerialization.data(withJSONObject: message),
              let string = String(data: data, encoding: .utf8) else { return }

        webSocketTask?.send(.string(string)) { error in
            if let error = error {
                print("WebSocket send error: \(error)")
            }
        }
    }

    private func receiveMessage() {
        webSocketTask?.receive { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let message):
                    if case .string(let text) = message,
                       let data = text.data(using: .utf8),
                       let dict = try? JSONDecoder().decode(VerdictPayload.self, from: data) {
                        let check = ClaimCheck(
                            id: UUID(),
                            user: dict.user,
                            claim: dict.claim,
                            verdict: dict.verdict,
                            explanation: dict.explanation
                        )
                        self?.onVerdictReceived?(check)
                    }
                    self?.receiveMessage()
                case .failure:
                    self?.isConnected = false
                }
            }
        }
    }

    func disconnect() {
        webSocketTask?.cancel(with: .normalClosure, reason: nil)
        isConnected = false
    }
}

private struct VerdictPayload: Decodable {
    let type: String
    let user: String
    let claim: String
    let verdict: Verdict
    let explanation: String
}
