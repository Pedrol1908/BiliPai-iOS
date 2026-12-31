import Foundation

extension BiliAPI {
    /// 直播间天选红包信息（上游 getLiveRedPocketInfo / getLotteryInfoWeb）
    func liveRedPocket(roomID: Int) async throws -> LiveRedPocketInfo? {
        let data = try await transport.fetchData(
            "https://api.live.bilibili.com/xlive/lottery-interface/v1/lottery/getLotteryInfoWeb",
            params: [("roomid", "\(roomID)")]
        )
        return Self.parseLiveRedPocket(data)
    }

    static func parseLiveRedPocket(_ data: Data) -> LiveRedPocketInfo? {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              intValue(root["code"]) == 0,
              let payload = root["data"] as? [String: Any],
              let pockets = payload["popularity_red_pocket"] as? [[String: Any]],
              let pocket = pockets.first else { return nil }
        let lotId = int64Value(pocket["lot_id"])
        guard lotId > 0 else { return nil }
        let current = int64Value(pocket["current_time"])
        let end = int64Value(pocket["end_time"])
        let remaining = max(0, Int(min(end - current, Int64(Int32.max))))
        var awards: [String] = []
        if let rawAwards = pocket["awards"] as? [[String: Any]] {
            for award in rawAwards {
                let name = award["gift_name"] as? String ?? ""
                guard !name.isEmpty else { continue }
                let count = max(1, intValue(award["num"]))
                awards.append("\(name) x\(count)")
                if awards.count >= 3 { break }
            }
        }
        return LiveRedPocketInfo(
            lotId: lotId,
            senderName: pocket["sender_name"] as? String ?? "",
            danmu: pocket["danmu"] as? String ?? "",
            h5Url: pocket["h5_url"] as? String ?? "",
            awardsText: awards.joined(separator: "、"),
            totalPrice: intValue(pocket["total_price"]),
            userStatus: intValue(pocket["user_status"]),
            remainingSeconds: remaining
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
}
