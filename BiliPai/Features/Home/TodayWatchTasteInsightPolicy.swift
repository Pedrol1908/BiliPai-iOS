import Foundation

/// 上游 TodayWatchTasteInsightPolicy.kt 的 Swift 对照：今日推荐口味洞察 UI 模型构建。
struct TodayWatchTasteSignalUiModel: Equatable { let label: String; let value: String }
struct TodayWatchRecentDislikedVideoUiModel: Equatable { let title: String; let subtitle: String }
struct TodayWatchTasteInsightState: Equatable { let modeTitle: String; let modeSummary: String; let preferredCreators: [TodayWatchTasteSignalUiModel]; let negativeSignals: [TodayWatchTasteSignalUiModel]; let recentDislikedVideos: [TodayWatchRecentDislikedVideoUiModel] }
struct CreatorSignalSnapshot: Equatable { let mid: Int64; let name: String; let score: Double; let watchCount: Int }
struct TodayWatchDislikedVideoSnapshot: Equatable { let title: String; let bvid: String; let creatorName: String; let creatorMid: Int64; let dislikedAtMillis: Int64 }
struct TodayWatchFeedbackSnapshot: Equatable { let dislikedKeywords: [String]; let dislikedCreatorMids: [Int64]; let recentDislikedVideos: [TodayWatchDislikedVideoSnapshot] }
enum TodayWatchPluginMode: Equatable { case relax, learn }

enum TodayWatchTasteInsightPolicy {
    static func buildState(mode: TodayWatchPluginMode, feedbackSnapshot: TodayWatchFeedbackSnapshot, creatorSignals: [CreatorSignalSnapshot]) -> TodayWatchTasteInsightState {
        let preferred = creatorSignals.sorted { $0.score > $1.score }.prefix(5).map { signal in
            TodayWatchTasteSignalUiModel(label: signal.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "UP主\(signal.mid)" : signal.name, value: "\(signal.watchCount) 次")
        }
        let keywords = feedbackSnapshot.dislikedKeywords.prefix(8).map { TodayWatchTasteSignalUiModel(label: $0, value: "已降权") }
        let creators = feedbackSnapshot.dislikedCreatorMids.prefix(4).map { TodayWatchTasteSignalUiModel(label: "UP主\($0)", value: "已降权") }
        let recent = feedbackSnapshot.recentDislikedVideos.sorted { $0.dislikedAtMillis > $1.dislikedAtMillis }.prefix(6).map { video in
            let subtitle: String
            if !video.creatorName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { subtitle = video.creatorName }
            else if video.creatorMid > 0 { subtitle = "UP主\(video.creatorMid)" }
            else { subtitle = "未知 UP" }
            return TodayWatchRecentDislikedVideoUiModel(title: video.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? video.bvid : video.title, subtitle: subtitle)
        }
        let modeTitle = mode == .relax ? "今晚轻松看" : "深度学习看"
        let modeSummary = mode == .relax ? "优先短时长、低刺激、近期更新和轻松主题；降低硬核学习与高刺激内容。" : "优先教程、科普、技术、复盘和中长时长内容；降低短平快娱乐内容。"
        return TodayWatchTasteInsightState(modeTitle: modeTitle, modeSummary: modeSummary, preferredCreators: Array(preferred), negativeSignals: keywords + creators, recentDislikedVideos: Array(recent))
    }
}