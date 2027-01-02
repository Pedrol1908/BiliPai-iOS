import Foundation

/// 上游 ArticleMediaCardInteractionPolicy.kt 的 Swift 对照：失效媒体卡目标、内容 id 归一化与预约提示。
struct ArticleUnavailableTarget: Equatable {
    let label: String
    let url: String
}

struct ArticleReserveButtonStyle: Equatable {
    var toast: String? = nil
}

struct ArticleReserveButton: Equatable {
    var jump_url: String = ""
    var status: Int = 0
    var type: Int = 0
    var check: ArticleReserveButtonStyle? = nil
    var uncheck: ArticleReserveButtonStyle? = nil
}

struct ArticleReserveInfo: Equatable {
    var state: Int = 0
    var rid: Int64 = 0
    var button: ArticleReserveButton? = nil
}

struct OpusLinkCard: Equatable {
    var type: String = ""
    var reserve: ArticleReserveInfo? = nil
}

let ARTICLE_MEDIA_CARD_TYPE_RESERVE = "ARTICLE_MEDIA_CARD_TYPE_RESERVE"

enum ArticleMediaCardInteractionPolicy {
    static func resolveArticleUnavailableTargets(contentId: String) -> [ArticleUnavailableTarget] {
        let id = contentId.trimmingCharacters(in: .whitespacesAndNewlines)
        if id.range(of: "^BV[a-zA-Z0-9]{10}$", options: .regularExpression) != nil {
            return [ArticleUnavailableTarget(label: "视频", url: "https://www.bilibili.com/video/" + id)]
        }
        func positiveNumber(_ value: String) -> Int64? {
            if value.isEmpty || !value.allSatisfy({ $0.isNumber }) { return nil }
            guard let number = Int64(value), number > 0 else { return nil }
            return number
        }
        let prefix = String(id.prefix(2)).lowercased()
        if prefix == "av" || prefix == "cv" {
            guard let number = positiveNumber(String(id.dropFirst(2))) else { return [] }
            if prefix == "av" { return [ArticleUnavailableTarget(label: "视频", url: "https://www.bilibili.com/video/av" + String(number))] }
            return [ArticleUnavailableTarget(label: "专栏", url: "https://www.bilibili.com/read/cv" + String(number))]
        }
        guard let number = positiveNumber(id) else { return [] }
        return [
            ArticleUnavailableTarget(label: "视频", url: "https://www.bilibili.com/video/av" + String(number)),
            ArticleUnavailableTarget(label: "动态 / 图文", url: "https://www.bilibili.com/opus/" + String(number)),
            ArticleUnavailableTarget(label: "专栏", url: "https://www.bilibili.com/read/cv" + String(number))
        ]
    }

    static func resolveArticleUnavailableContentId(_ raw: String) -> String? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty || trimmed == "0" { return nil }
        let lower = trimmed.lowercased()
        if lower == "undefined" || lower == "null" { return nil }
        return trimmed
    }

    private static func resolveReserveActionEnabled(_ card: OpusLinkCard) -> Bool {
        card.reserve?.button != nil && card.reserve?.state != -1
    }

    static func resolveArticleReserveNotice(card: OpusLinkCard, dynamicId: String) -> String? {
        if card.type != ARTICLE_MEDIA_CARD_TYPE_RESERVE { return nil }
        guard let reserve = card.reserve else { return "预约信息暂不可用" }
        if reserve.state == -1 { return "预约已结束" }
        if reserve.rid <= 0 { return "预约信息暂不可用" }
        guard let button = reserve.button else { return "预约信息暂不可用" }
        if !button.jump_url.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return nil }
        if !resolveReserveActionEnabled(card) {
            let style = button.status == button.type ? (button.check ?? button.uncheck) : button.uncheck
            if let toast = style?.toast, !toast.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return toast }
            return "当前预约不可操作"
        }
        return dynamicId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "当前专栏暂不支持直接预约" : nil
    }
}