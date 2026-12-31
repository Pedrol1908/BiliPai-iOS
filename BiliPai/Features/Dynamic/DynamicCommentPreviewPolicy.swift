import Foundation

/// 上游 dynamic/components/DynamicCommentPreviewPolicy.kt 的 Swift 对照：动态评论摘要可见项、点击参数合并与评论定位目标解析。
struct DynamicInteractionPreviewItem: Equatable {
    var type: Int = 0
    var uri: String = ""
    var extendClickParam: [String: String] = [:]
    var desc: String? = nil
}

struct DynamicCommentPreviewNavigation: Equatable {
    let dynamicId: String
    let commentRootRpid: Int64
    let commentTargetRpid: Int64
    let openComments: Bool
}

struct DynamicInteractionPreview: Equatable {
    let item: DynamicInteractionPreviewItem
    let commentTarget: DynamicCommentPreviewNavigation?
}

func shouldRenderDynamicRichText(_ text: String?) -> Bool {
    guard let trimmed = text?.trimmingCharacters(in: .whitespacesAndNewlines) else { return false }
    return !trimmed.isEmpty
}

func resolveVisibleDynamicInteractionItems(dynamicId: String, subject: DynamicCommentTarget?, items: [DynamicInteractionPreviewItem], commentPreviewVisible: Bool) -> [DynamicInteractionPreview] {
    var result: [DynamicInteractionPreview] = []
    for item in items {
        guard shouldRenderDynamicRichText(item.desc) else { continue }
        if item.type == 1 {
            guard commentPreviewVisible, let target = resolveDynamicCommentPreviewTarget(dynamicId: dynamicId, subject: subject, item: item), target.commentRootRpid > 0 || target.commentTargetRpid > 0 else { continue }
            result.append(DynamicInteractionPreview(item: item, commentTarget: target))
        } else {
            result.append(DynamicInteractionPreview(item: item, commentTarget: nil))
        }
    }
    return result
}

private let dynamicPreviewAllowedChars: CharacterSet = {
    var set = CharacterSet.alphanumerics
    set.insert(charactersIn: "-._~")
    return set
}()

private func dynamicEncodeURLComponent(_ value: String) -> String {
    value.addingPercentEncoding(withAllowedCharacters: dynamicPreviewAllowedChars) ?? value
}

/// 官方点击参数覆盖 URI 同名参数；保留原始查询片段顺序与原始编码，最后追加官方参数并保留 fragment。
func mergeCommentPreviewClickParams(url: String, params: [String: String]) -> String? {
    if params.isEmpty { return url }
    guard URL(string: url) != nil else { return nil }
    let fragment: String?
    let beforeHash: String
    if let hashIndex = url.firstIndex(of: "#") {
        beforeHash = String(url[..<hashIndex])
        fragment = String(url[url.index(after: hashIndex)...])
    } else {
        beforeHash = url
        fragment = nil
    }
    let base: String
    let rawQuery: String?
    if let queryIndex = beforeHash.firstIndex(of: "?") {
        base = String(beforeHash[..<queryIndex])
        rawQuery = String(beforeHash[beforeHash.index(after: queryIndex)...])
    } else {
        base = beforeHash
        rawQuery = nil
    }
    var output = base
    var hasQuery = false
    if let rawQuery = rawQuery {
        for part in rawQuery.split(separator: "&", omittingEmptySubsequences: false).map(String.init) {
            if part.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { continue }
            let rawKey = part.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false).first.map(String.init) ?? part
            let key = rawKey.removingPercentEncoding ?? rawKey
            if params[key] != nil { continue }
            output += hasQuery ? "&" : "?"
            output += part
            hasQuery = true
        }
    }
    for key in params.keys.sorted() {
        guard let value = params[key] else { continue }
        output += hasQuery ? "&" : "?"
        output += dynamicEncodeURLComponent(key)
        output += "="
        output += dynamicEncodeURLComponent(value)
        hasQuery = true
    }
    if let fragment = fragment { output += "#" + fragment }
    return output
}

private func dynamicPreviewQueryValues(_ url: String, keys: [String]) -> [Int64] {
    guard let queryIndex = url.firstIndex(of: "?") else { return [] }
    var query = String(url[url.index(after: queryIndex)...])
    if let hashIndex = query.firstIndex(of: "#") { query = String(query[..<hashIndex]) }
    var values: [Int64] = []
    for part in query.split(separator: "&") {
        let pair = part.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
        guard pair.count == 2 else { continue }
        let key = String(pair[0]).removingPercentEncoding ?? String(pair[0])
        guard keys.contains(key), let value = Int64(String(pair[1]).trimmingCharacters(in: .whitespacesAndNewlines)) else { continue }
        values.append(value)
    }
    return values
}

private func dynamicPreviewPathId(_ url: String, prefixes: [String]) -> String? {
    let trimmed = url.trimmingCharacters(in: .whitespacesAndNewlines)
    for prefix in prefixes where trimmed.hasPrefix(prefix) {
        var rest = String(trimmed.dropFirst(prefix.count))
        if let cut = rest.firstIndex(where: { $0 == "?" || $0 == "#" || $0 == "/" }) { rest = String(rest[..<cut]) }
        if !rest.isEmpty { return rest }
    }
    return nil
}

private func parseDynamicCommentPreviewLocation(_ url: String, dynamicId: String, subject: DynamicCommentTarget?) -> DynamicCommentPreviewNavigation? {
    let rootKeys = ["comment_root_id", "comment_root_rpid", "root_rpid", "rootReplyId"]
    let replyKeys = ["comment_target_id", "comment_target_rpid", "target_rpid", "targetReplyId"]
    let root = dynamicPreviewQueryValues(url, keys: rootKeys).first ?? 0
    let reply = dynamicPreviewQueryValues(url, keys: replyKeys).first ?? 0
    // 动态详情链接：仅当目标动态 ID 与当前动态一致时采用其评论定位。
    if let id = dynamicPreviewPathId(url, prefixes: ["bilibili://following/detail/", "https://t.bilibili.com/", "http://t.bilibili.com/", "bilibili://dynamic/"]) {
        guard id == dynamicId else { return nil }
        guard root > 0 || reply > 0 else { return nil }
        return DynamicCommentPreviewNavigation(dynamicId: dynamicId, commentRootRpid: root, commentTargetRpid: reply, openComments: true)
    }
    // 视频链接：评论主体必须为 type=1 且 aid 匹配（支持 av 号；BV 号由 IdUtils 在调用方换算）。
    if let rawId = dynamicPreviewPathId(url, prefixes: ["bilibili://video/", "https://www.bilibili.com/video/", "http://www.bilibili.com/video/"]) {
        let aid: Int64?
        if rawId.lowercased().hasPrefix("av") { aid = Int64(rawId.dropFirst(2)) } else { aid = Int64(rawId) }
        guard let subject = subject, subject.type == 1, aid == subject.oid, root > 0 || reply > 0 else { return nil }
        return DynamicCommentPreviewNavigation(dynamicId: dynamicId, commentRootRpid: root, commentTargetRpid: reply, openComments: true)
    }
    // 专栏链接：评论主体必须为 type=12 且专栏号匹配。
    if let rawId = dynamicPreviewPathId(url, prefixes: ["bilibili://article/", "https://www.bilibili.com/read/cv", "http://www.bilibili.com/read/cv"]) {
        let articleId = Int64(rawId.replacingOccurrences(of: "cv", with: "", options: .caseInsensitive))
        guard let subject = subject, subject.type == 12, articleId == subject.oid, root > 0 || reply > 0 else { return nil }
        return DynamicCommentPreviewNavigation(dynamicId: dynamicId, commentRootRpid: root, commentTargetRpid: reply, openComments: true)
    }
    return nil
}

/// 官方点击参数覆盖 URI 同名参数；没有独立 URI 时应用到当前动态评论入口；AT rid 是用户 mid，不能作为摘要身份。
func resolveDynamicCommentPreviewTarget(dynamicId: String, subject: DynamicCommentTarget?, item: DynamicInteractionPreviewItem) -> DynamicCommentPreviewNavigation? {
    if item.type != 1 || dynamicId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return nil }
    let trimmedUri = item.uri.trimmingCharacters(in: .whitespacesAndNewlines)
    let previewUri = trimmedUri.isEmpty ? "bilibili://following/detail/\(dynamicId)" : trimmedUri
    if let merged = mergeCommentPreviewClickParams(url: previewUri, params: item.extendClickParam),
       let location = parseDynamicCommentPreviewLocation(merged, dynamicId: dynamicId, subject: subject) {
        return location
    }
    return DynamicCommentPreviewNavigation(dynamicId: dynamicId, commentRootRpid: 0, commentTargetRpid: 0, openComments: true)
}