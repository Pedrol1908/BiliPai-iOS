import Foundation

/// 上游 dynamic/components/DynamicSaveImage.kt 的 Swift 对照：动态保存图片元数据规格（作者/标题/正文/链接/生成时间）。
struct DynamicSaveImageSpec: Equatable {
    var authorName: String
    var title: String
    var body: String
    var dynamicUrl: String
    var generatedAt: String
}

func formatDynamicSaveImageDate(_ millis: Int64, timeZone: TimeZone = .current) -> String {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = timeZone
    formatter.dateFormat = "yyyy-MM-dd HH:mm"
    return formatter.string(from: Date(timeIntervalSince1970: Double(millis) / 1000))
}

/// 正文优先 desc.text，其次 opus.summary.text，均为空时回退占位文案；作者为空回退“未知用户”。
func buildDynamicSaveImageSpec(authorName: String, descText: String, opusTitle: String = "", opusSummaryText: String = "", dynamicId: String, generatedAtMillis: Int64 = Int64(Date().timeIntervalSince1970 * 1000), timeZone: TimeZone = .current) -> DynamicSaveImageSpec {
    var body = descText
    if body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { body = opusSummaryText }
    if body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { body = "（该动态没有文字内容）" }
    let author = authorName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "未知用户" : authorName
    return DynamicSaveImageSpec(authorName: author, title: opusTitle, body: body, dynamicUrl: "https://t.bilibili.com/\(dynamicId.trimmingCharacters(in: .whitespacesAndNewlines))", generatedAt: formatDynamicSaveImageDate(generatedAtMillis, timeZone: timeZone))
}

func resolveDynamicSaveImageUrl(_ dynamicId: String) -> String? {
    let trimmed = dynamicId.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? nil : "https://t.bilibili.com/\(trimmed)"
}