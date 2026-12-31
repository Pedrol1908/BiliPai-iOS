import Foundation

/// 上游 DynamicTranslationPolicy.kt 的 Swift 对照：动态正文翻译入口判定与系统翻译链接打开。
enum DynamicTranslationPolicy {
    static func shouldOfferDynamicTranslation(text: String) -> Bool {
        if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return false }
        return CommentTranslationPolicy.shouldOfferCommentTranslation(switchValue: nil, message: text, oid: 1, rpid: 1)
    }

    /// Android 端通过 ACTION_TRANSLATE / ACTION_PROCESS_TEXT 调起系统翻译；iOS 端以系统分享/翻译 URL 作为等效入口。
    static func launchSystemTextTranslation(text: String, openURL: (URL) -> Bool) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return false }
        var components = URLComponents(string: "https://translate.google.com/")
        components?.queryItems = [URLQueryItem(name: "text", value: trimmed), URLQueryItem(name: "sl", value: "auto"), URLQueryItem(name: "tl", value: "zh-CN")]
        guard let url = components?.url else { return false }
        return openURL(url)
    }
}