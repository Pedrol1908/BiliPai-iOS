import Foundation

enum LiveDanmakuError: LocalizedError {
    case notLoggedIn
    case missingCSRF
    case emptyMessage
    case rejected(code: Int, message: String)

    var errorDescription: String? {
        switch self {
        case .notLoggedIn: return "请先登录后再发送直播弹幕"
        case .missingCSRF: return "登录态缺少 CSRF，请重新登录后再试"
        case .emptyMessage: return "请输入弹幕内容"
        case .rejected(let code, let message): return message.isEmpty ? "发送失败（\(code)）" : message
        }
    }
}

extension BiliAPI {
    /// 发送直播弹幕（上游 sendLiveDanmaku / https://api.live.bilibili.com/msg/send 表单）
    func sendLiveDanmaku(roomID: Int, message: String, color: Int = 16777215, fontSize: Int = 25, mode: Int = 1, dmType: Int? = nil, emoticonOptions: String? = nil) async throws -> LiveDanmakuSendResult {
        let text = message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { throw LiveDanmakuError.emptyMessage }
        guard vault.isLoggedIn else { throw LiveDanmakuError.notLoggedIn }
        let csrf = vault.cookies["bili_jct"] ?? ""
        guard !csrf.isEmpty else { throw LiveDanmakuError.missingCSRF }
        var params: [(String, String)] = [
            ("roomid", "\(roomID)"), ("msg", text), ("color", "\(color)"),
            ("fontsize", "\(fontSize)"), ("mode", "\(mode)"), ("bubble", "0"),
            ("rnd", "\(Int(Date().timeIntervalSince1970))"),
            ("web_location", "444.8"),
            ("csrf", csrf), ("csrf_token", csrf)
        ]
        if let dmType { params.append(("dm_type", "\(dmType)")) }
        if let emoticonOptions { params.append(("emoticonOptions", emoticonOptions)) }
        if dmType == nil { params.append(("reply_type", "0")) }
        let data = try await transport.postFormRaw("https://api.live.bilibili.com/msg/send", params: params, wbi: true)
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw BiliError.decoding("直播弹幕返回格式异常")
        }
        let code = Self.liveIntValue(root["code"])
        if code != 0 {
            let message = (root["message"] as? String).flatMap { $0.isEmpty ? nil : $0 }
                ?? (root["msg"] as? String) ?? "发送失败"
            throw LiveDanmakuError.rejected(code: code, message: message)
        }
        let payload = root["data"] as? [String: Any]
        let modeInfo = payload?["mode_info"] as? [String: Any]
        let audited = Self.liveIntValue(modeInfo?["is_audited"]) == 1 || (modeInfo?["is_audited"] as? String) == "1"
        return LiveDanmakuSendResult(audited: audited, content: payload?["dm_content"] as? String)
    }

    private static func liveIntValue(_ any: Any?) -> Int {
        if let number = any as? NSNumber { return number.intValue }
        if let text = any as? String { return Int(text) ?? 0 }
        return 0
    }
}
