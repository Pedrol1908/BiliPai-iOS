import Foundation

/// 上游 VideoInfoDisplayPolicy.kt 的 Swift 对照：视频信息区入口显隐、紧凑布局、UP 统计文案、发布时间强调与荣誉徽标。
let UP_INFO_COMPACT_WIDTH_THRESHOLD_DP = 320

enum VideoInfoDisplayPolicy {
    static func shouldShowVideoNoteEntry(isVideoLoaded: Bool, aid: Int64) -> Bool { isVideoLoaded && aid > 0 }
    static func shouldShowInlineOwnerIdentity(showOwnerAvatar: Bool) -> Bool { !showOwnerAvatar }
    static func shouldUseCompactUpInfoLayout(widthDp: Int) -> Bool { widthDp >= 1 && widthDp < UP_INFO_COMPACT_WIDTH_THRESHOLD_DP }

    static func resolveVideoDetailOwnerStatsLabels(followerCount: Int?, videoCount: Int?, statFormatter: (Int64) -> String = { String($0) }) -> [String] {
        var labels: [String] = []
        if let followerCount, followerCount >= 0 { labels.append(statFormatter(Int64(followerCount)) + "粉丝") }
        if let videoCount, videoCount >= 0 { labels.append(statFormatter(Int64(videoCount)) + "视频") }
        return labels
    }

    static func resolveVideoDetailOnlineCountText(showOnlineCount: Bool, onlineCount: String) -> String {
        showOnlineCount ? onlineCount.trimmingCharacters(in: .whitespacesAndNewlines) : ""
    }

    static func shouldStackSponsorLabelAboveTitle(label: String) -> Bool { label.utf16.count > 10 }

    private static let currentAffairsPartitionKeywords = ["资讯", "热点", "环球", "社会", "新闻", "时政"]
    private static let currentAffairsTitleKeywords = ["时政", "新闻", "快讯", "发布会", "记者会", "回应", "通报", "局势", "突发", "声明", "公告", "联合国", "白宫", "国务院", "外交部", "国防部", "两会", "俄乌", "巴以", "选举"]

    static func shouldEmphasizePrecisePublishTime(partitionName: String, title: String) -> Bool {
        let p = partitionName.lowercased(); let t = title.lowercased()
        return currentAffairsPartitionKeywords.contains { p.contains($0) } || currentAffairsTitleKeywords.contains { t.contains($0) }
    }

    static func defaultPublishTimeText(_ timestampSeconds: Int64, nowMs: Int64) -> String {
        if timestampSeconds <= 0 { return "" }
        let date = Date(timeIntervalSince1970: TimeInterval(timestampSeconds))
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "MM-dd HH:mm"
        return formatter.string(from: date)
    }

    static func defaultPrecisePublishTimeText(_ timestampSeconds: Int64) -> String {
        let date = Date(timeIntervalSince1970: TimeInterval(timestampSeconds))
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return formatter.string(from: date)
    }

    static func resolvePublishTimeRowText(pubdate: Int64, partitionName: String, title: String, nowMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000), publishTimeFormatter: ((Int64, Int64) -> String)? = nil, preciseFormatter: ((Int64) -> String)? = nil) -> String {
        if pubdate <= 0 { return "" }
        let relativeText = (publishTimeFormatter ?? defaultPublishTimeText)(pubdate, nowMs)
        if relativeText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return "" }
        if shouldEmphasizePrecisePublishTime(partitionName: partitionName, title: title) {
            let preciseText = (preciseFormatter ?? defaultPrecisePublishTimeText)(pubdate)
            let dateForm = relativeText.range(of: "^\\d{4}-\\d{1,2}-\\d{1,2}$", options: .regularExpression) != nil || relativeText.range(of: "^\\d{1,2}-\\d{1,2}$", options: .regularExpression) != nil
            return dateForm ? "发布时间 " + preciseText : "发布时间 " + relativeText + "  ·  " + preciseText
        }
        return relativeText
    }

    static func resolveCompactPublishTimeRowText(pubdate: Int64, nowMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000), publishTimeFormatter: ((Int64, Int64) -> String)? = nil) -> String {
        if pubdate <= 0 { return "" }
        let relativeText = (publishTimeFormatter ?? defaultPublishTimeText)(pubdate, nowMs)
        return relativeText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "" : "发布于 " + relativeText
    }

    static func resolveDynamicPublishTimeRowText(publishTs: Int64, title: String, nowMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000), publishTimeFormatter: ((Int64, Int64) -> String)? = nil, preciseFormatter: ((Int64) -> String)? = nil) -> String {
        if publishTs <= 0 { return "" }
        let relativeText = (publishTimeFormatter ?? defaultPublishTimeText)(publishTs, nowMs)
        if relativeText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return "" }
        if shouldEmphasizePrecisePublishTime(partitionName: "", title: title) {
            let preciseText = (preciseFormatter ?? defaultPrecisePublishTimeText)(publishTs)
            return "动态发布 " + relativeText + "  ·  " + preciseText
        }
        return "动态发布 " + relativeText
    }

    static func resolveVideoHonorChipText(type: Int, honorName: String, descContent: String?, weeklyRecommendNum: Int) -> String? {
        let trimmed = honorName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            return trimmed.replacingOccurrences(of: "第\\s*(\\d+)\\s*([期名])", with: "第$1$2", options: .regularExpression)
        }
        switch type {
        case 1: return "入站必刷收录"
        case 2: return weeklyRecommendNum > 0 ? "第\(weeklyRecommendNum)期每周必看" : "每周必看"
        case 3:
            if let number = Int(descContent ?? "") { return "全站排行榜最高第\(number)名" }
            return "全站排行榜上榜作品"
        case 4: return "热门"
        default: return nil
        }
    }

    static func resolveVideoHonorJumpUrl(type: Int, honorUrl: String, weeklyRecommendNum: Int, honorText: String = "") -> String? {
        switch type {
        case 1: return "bilibili://popular/all"
        case 2:
            var number: Int? = weeklyRecommendNum > 0 ? weeklyRecommendNum : nil
            if number == nil, let range = honorText.range(of: "第\\s*(\\d+)\\s*期", options: .regularExpression) {
                let digits = honorText[range].filter { $0.isNumber }
                if let value = Int(digits), value > 0 { number = value }
            }
            if number == nil, let range = honorUrl.range(of: "[?&]number=(\\d+)", options: .regularExpression) {
                let digits = honorUrl[range].filter { $0.isNumber }
                if let value = Int(digits), value > 0 { number = value }
            }
            return "bilibili://popular/weekly" + (number.map { "?number=\($0)" } ?? "")
        case 3: return "bilibili://popular/rank"
        case 4: return "bilibili://popular/comprehensive"
        default: return honorUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : honorUrl
        }
    }
}