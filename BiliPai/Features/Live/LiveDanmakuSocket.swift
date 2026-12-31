import Foundation

/// B 站直播弹幕 WebSocket（wss://broadcastlv.chat.bilibili.com/sub）
/// 自写二进制包头 + zlib 解压 + DANMU_MSG 解析，零第三方依赖
final class LiveDanmakuSocket: NSObject, ObservableObject, URLSessionWebSocketDelegate {
    private var session: URLSession?
    private var task: URLSessionWebSocketTask?
    private var heartbeat: Timer?
    var onMessage: ((String) -> Void)?
    var onSuperChat: ((LiveSuperChatMessage) -> Void)?

    func connect(roomID: Int) {
        disconnect()
        let config = URLSessionConfiguration.ephemeral
        session = URLSession(configuration: config, delegate: self, delegateQueue: nil)
        guard let url = URL(string: "wss://broadcastlv.chat.bilibili.com/sub") else { return }
        let ws = session!.webSocketTask(with: url)
        task = ws
        ws.resume()
        let auth = "{\"uid\":0,\"roomid\":\(roomID)}"
        ws.send(.data(Self.packet(authData: Data(auth.utf8), operation: 7))) { [weak self] error in
            if let error { print("live ws auth error: \(error)") }
            guard error == nil else { return }
            self?.startHeartbeat()
            self?.receiveLoop()
        }
    }

    func disconnect() {
        heartbeat?.invalidate()
        heartbeat = nil
        task?.cancel(with: .normalClosure, reason: nil)
        task = nil
        session?.invalidateAndCancel()
        session = nil
    }

    private func startHeartbeat() {
        heartbeat?.invalidate()
        heartbeat = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            self?.task?.send(.data(Self.packet(authData: Data(), operation: 2))) { _ in }
        }
    }

    private func receiveLoop() {
        task?.receive { [weak self] result in
            switch result {
            case .success(let message):
                if case .data(let data) = message { self?.handleFrame(data) }
                self?.receiveLoop()
            case .failure:
                break
            }
        }
    }

    private func handleFrame(_ data: Data) {
        guard data.count >= 16 else { return }
        let op = data.withUnsafeBytes { $0.load(fromByteOffset: 8, as: UInt32.self).bigEndian }
        guard op == 5 else { return }
        var offset = 16
        while offset + 4 <= data.count {
            let len = Int(data.withUnsafeBytes { $0.load(fromByteOffset: offset, as: UInt32.self).bigEndian })
            offset += 4
            guard len > 0, offset + len <= data.count else { break }
            let body = data[data.index(data.startIndex, offsetBy: offset)..<data.index(data.startIndex, offsetBy: offset + len)]
            offset += len
            let inflated = (try? (body as NSData).decompressed(using: .zlib)) as Data?
            let jsonData = inflated ?? body
            guard let obj = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any],
                  let cmd = obj["cmd"] as? String else { continue }
            if cmd == "DANMU_MSG", let info = obj["info"] as? [Any], info.count > 1,
               let detail = info[1] as? [Any], detail.count > 1, let text = detail[1] as? String {
                onMessage?(text)
            } else if cmd == "SUPER_CHAT_MESSAGE", let data = obj["data"] as? [String: Any] {
                let id = (data["id"] as? String) ?? String(describing: data["id"] ?? Int(Date().timeIntervalSince1970))
                let user = data["user_info"] as? [String: Any]
                let uname = (user?["uname"] as? String) ?? "用户"
                let message = (data["message"] as? String) ?? ""
                let price = (data["price"] as? NSNumber)?.intValue ?? (data["price"] as? Int) ?? 0
                let duration = (data["time"] as? NSNumber)?.intValue ?? (data["time"] as? Int) ?? 60
                let face = user?["face"] as? String
                onSuperChat?(LiveSuperChatMessage(id: id, uname: uname, message: message, price: price, duration: duration, face: face))
            } else if cmd == "SEND_GIFT", let data = obj["data"] as? [String: Any],
                      let uname = data["uname"] as? String, let giftName = data["giftName"] as? String {
                let num = (data["num"] as? NSNumber)?.intValue ?? (data["num"] as? Int) ?? 1
                onMessage?("🎁 \(uname) 投喂 \(giftName) ×\(num)")
            }
        }
    }

    private static func packet(authData: Data, operation: UInt32) -> Data {
        var out = Data()
        var total = UInt32(16 + authData.count).bigEndian
        var headerLen = UInt16(16).bigEndian
        var version = UInt16(1).bigEndian
        var op = operation.bigEndian
        var seq = UInt32(1).bigEndian
        withUnsafeBytes(of: &total) { out.append(contentsOf: $0) }
        withUnsafeBytes(of: &headerLen) { out.append(contentsOf: $0) }
        withUnsafeBytes(of: &version) { out.append(contentsOf: $0) }
        withUnsafeBytes(of: &op) { out.append(contentsOf: $0) }
        withUnsafeBytes(of: &seq) { out.append(contentsOf: $0) }
        out.append(authData)
        return out
    }
}