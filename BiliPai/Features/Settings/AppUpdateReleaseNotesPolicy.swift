import Foundation

/// 上游 AppUpdateReleaseNotesPolicy.kt 的 Swift 对照：更新说明空占位与 Markdown 风格块解析。
enum AppUpdateReleaseNotesBlock: Equatable {
    case heading(text: String, level: Int)
    case bullet(text: String, ordered: Bool)
    case divider
    case paragraph(text: String)
}

enum AppUpdateReleaseNotesPolicy {
    static let emptyPlaceholder = "暂无更新说明"

    static func resolveUpdateReleaseNotesText(_ releaseNotes: String) -> String {
        let trimmed = releaseNotes.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? emptyPlaceholder : trimmed
    }

    private static func matches(_ pattern: String, _ line: String) -> Bool {
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return false }
        let range = NSRange(location: 0, length: (line as NSString).length)
        return regex.firstMatch(in: line, range: range) != nil
    }

    static func parseUpdateReleaseNotes(_ releaseNotes: String) -> [AppUpdateReleaseNotesBlock] {
        let normalized = resolveUpdateReleaseNotesText(releaseNotes)
        return normalized.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .map { line in
                if matches("^#{1,2}\\s+.+", line) {
                    let level = line.prefix { $0 == "#" }.count
                    return .heading(text: String(line.dropFirst(level)).trimmingCharacters(in: .whitespacesAndNewlines), level: level)
                }
                if line == "---" || line == "***" || line == "___" { return .divider }
                if matches("^[-*+]\\s+.+", line) {
                    return .bullet(text: String(line.dropFirst()).trimmingCharacters(in: .whitespacesAndNewlines), ordered: false)
                }
                if matches("^\\d+[.)]\\s+.+", line) {
                    let text = line.replacingOccurrences(of: "^\\d+[.)]\\s+", with: "", options: .regularExpression)
                    return .bullet(text: text, ordered: true)
                }
                return .paragraph(text: line)
            }
    }
}