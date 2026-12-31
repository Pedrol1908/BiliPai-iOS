import Foundation

extension BiliAPI {
    /// 直播间投票快照（上游 getLiveVoteSnapshot：votePanel + voteHistory 原始 JSON 解析）
    func liveVoteSnapshot(roomID: Int) async throws -> LiveVoteSnapshot {
        let panelData = try await transport.fetchData(
            "https://api.live.bilibili.com/xlive/app-room/v1/dm/interaction/votePanel",
            params: [("room_id", "\(roomID)")]
        )
        let historyData = try await transport.fetchData(
            "https://api.live.bilibili.com/xlive/app-room/v1/dm/interaction/voteHistory",
            params: [("room_id", "\(roomID)")]
        )
        return LiveVoteSnapshot(current: Self.parseLiveVotePanel(panelData), history: Self.parseLiveVoteHistory(historyData))
    }

    static func parseLiveVotePanel(_ data: Data) -> LiveVoteInfo? {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              intValue(root["code"]) == 0,
              let payload = root["data"] as? [String: Any],
              let info = payload["vote_info"] as? [String: Any] else { return nil }
        return parseLiveVoteInfo(info)
    }

    static func parseLiveVoteHistory(_ data: Data) -> [LiveVoteInfo] {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              intValue(root["code"]) == 0,
              let payload = root["data"] as? [String: Any],
              let history = payload["history"] as? [[String: Any]] else { return [] }
        return history.compactMap { parseLiveVoteInfo($0) }
    }

    private static func parseLiveVoteInfo(_ json: [String: Any]) -> LiveVoteInfo? {
        let question = (json["question"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !question.isEmpty else { return nil }
        var options: [LiveVoteOption] = []
        if let rawOptions = json["options"] as? [[String: Any]] {
            for option in rawOptions {
                let desc = (option["desc"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                guard !desc.isEmpty else { continue }
                let percent = min(max(doubleValue(option["percent"]), 0), 1)
                options.append(LiveVoteOption(id: intValue(option["idx"]), description: desc, percent: percent))
            }
        }
        return LiveVoteInfo(
            status: intValue(json["status"]),
            question: question,
            options: options,
            durationMillis: int64Value(json["duration"]),
            remainingMillis: int64Value(json["left_duration"]),
            resultText: json["result_text"] as? String ?? "",
            endTimeText: json["etime_str"] as? String ?? "",
            interactionId: int64Value(json["interaction_id"])
        )
    }

    private static func intValue(_ any: Any?) -> Int {
        if let i = any as? Int { return i }
        if let s = any as? String { return Int(s) ?? 0 }
        if let d = any as? Double { return Int(d) }
        return 0
    }

    private static func int64Value(_ any: Any?) -> Int64 {
        if let i = any as? Int64 { return i }
        if let i = any as? Int { return Int64(i) }
        if let s = any as? String { return Int64(s) ?? 0 }
        if let d = any as? Double { return Int64(d) }
        return 0
    }

    private static func doubleValue(_ any: Any?) -> Double {
        if let d = any as? Double { return d }
        if let i = any as? Int { return Double(i) }
        if let s = any as? String { return Double(s) ?? 0 }
        return 0
    }
}
