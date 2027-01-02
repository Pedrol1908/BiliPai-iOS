import Foundation

/// 上游 home/TodayWatchTasteSheet.kt 的 Swift 对照：今日推荐兴趣画像与负反馈弹窗（常看 UP 计数、减少 UP/不感兴趣/屏蔽词三类撤销清理）。
struct TodayWatchTasteSpec: Equatable {
    var topUpCount: Int
    var dislikedCreatorCount: Int
    var dislikedKeywordCount: Int
    var dislikedVideoCount: Int
    var canUndoAny: Bool
}

func resolveTodayWatchTasteSpec(topUpCount: Int, dislikedCreatorCount: Int, dislikedKeywordCount: Int, dislikedVideoCount: Int) -> TodayWatchTasteSpec {
    let creators = max(dislikedCreatorCount, 0)
    let keywords = max(dislikedKeywordCount, 0)
    let videos = max(dislikedVideoCount, 0)
    return TodayWatchTasteSpec(topUpCount: max(topUpCount, 0), dislikedCreatorCount: creators, dislikedKeywordCount: keywords, dislikedVideoCount: videos, canUndoAny: creators + keywords + videos > 0)
}

func removeDislikedCreatorName(_ names: [String], removing name: String) -> [String] { names.filter { $0 != name } }
func removeDislikedKeyword(_ words: [String], removing word: String) -> [String] { words.filter { $0 != word } }
func removeDislikedVideo(_ ids: [Int64], removing id: Int64) -> [Int64] { ids.filter { $0 != id } }