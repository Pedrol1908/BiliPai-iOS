import Foundation

/// 上游 KeepsakeMoodWidgetPolicy.kt 的 Swift 对照：纪念册小组件展示模型、问候语、每日一句与深链解析。
struct KeepsakeWidgetDisplayModel: Equatable {
    let greeting: String
    let badge: String
    let bodyText: String
    let footerText: String
    var targetBvid: String = ""
    var isKeepsake: Bool = false
}

let KEEPSAKE_WIDGET_RECAP_DEEP_LINK = "bilipai://personal_recap"

enum KeepsakeMoodWidgetPolicy {
    private static let fallbackDailyQuotes: [String] = [
        "慢慢看，喜欢的作品值得留一点安静的时间。",
        "挑一部下饭视频，或者接着听完昨晚没听完的那一期。",
        "好故事不需要赶进度，今天也按自己的节奏看就好。",
        "把心动的一帧和完结时的感想留下来，以后再翻会很有意思。",
        "累的时候就放一段白噪音，让耳机陪你歇一会儿。",
    ]

    static func resolveKeepsakeWidgetDeepLink(_ display: KeepsakeWidgetDisplayModel) -> String? {
        display.targetBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? KEEPSAKE_WIDGET_RECAP_DEEP_LINK : nil
    }

    static func resolveKeepsakeWidgetGreeting(hourOfDay: Int) -> String {
        switch min(max(hourOfDay, 0), 23) {
        case 5...10: return "早安"
        case 11...13: return "午安"
        case 14...17: return "下午好"
        case 18...22: return "晚上好"
        default: return "夜深了，早点休息"
        }
    }

    private static func positiveMod(_ value: Int, _ divisor: Int) -> Int {
        let remainder = value % divisor
        return remainder >= 0 ? remainder : remainder + divisor
    }

    static func pickKeepsakeWidgetDisplayModel(records: [CompletionKeepsakeRecord], epochDay: Int64, hourOfDay: Int, manualOffset: Int = 0) -> KeepsakeWidgetDisplayModel {
        let greeting = resolveKeepsakeWidgetGreeting(hourOfDay: hourOfDay)
        let withReflection = records.filter { !$0.reflection.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        let pool = withReflection.isEmpty ? records : withReflection
        let seed = Int(truncatingIfNeeded: epochDay) + manualOffset
        if !pool.isEmpty {
            let picked = pool[positiveMod(seed, pool.count)]
            let reflection = picked.reflection.trimmingCharacters(in: .whitespacesAndNewlines)
            let bodyText = reflection.isEmpty ? "共看完 \(picked.episodeCount) 集，这一程已经收进纪念册。" : "“\(reflection)”"
            return KeepsakeWidgetDisplayModel(greeting: greeting, badge: picked.kind.badgeLabel, bodyText: bodyText, footerText: "\(picked.title) · 共 \(picked.episodeCount) 集", targetBvid: picked.bvid, isKeepsake: true)
        }
        let quote = fallbackDailyQuotes[positiveMod(seed, fallbackDailyQuotes.count)]
        return KeepsakeWidgetDisplayModel(greeting: greeting, badge: "每日一句", bodyText: quote, footerText: "BiliPai · 追完合集或番剧即可留下完结纪念", targetBvid: "", isKeepsake: false)
    }
}