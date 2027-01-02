import Foundation

/// 上游 video/danmaku/BasDanmakuFilterPolicy.kt 的 Swift 对照：BAS 弹幕显示判定（特殊弹幕开关、权重过滤、彩色过滤与屏蔽规则）。
struct BasDanmakuTypeFilterSettings: Equatable {
    var allowSpecial: Bool = true
    var allowColorful: Bool = true
}

struct DanmakuBlockRuleMatcher: Equatable {
    let pattern: String
    var isRegex: Bool = false
    var caseInsensitive: Bool = true

    func matches(content: String, userHash: String) -> Bool {
        let trimmed = pattern.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        if isRegex {
            let options: NSRegularExpression.Options = caseInsensitive ? [.caseInsensitive] : []
            guard let regex = try? NSRegularExpression(pattern: trimmed, options: options) else { return false }
            let range = NSRange(content.startIndex..<content.endIndex, in: content)
            return regex.firstMatch(in: content, options: [], range: range) != nil
        }
        if caseInsensitive { return content.range(of: trimmed, options: .caseInsensitive) != nil }
        return content.contains(trimmed)
    }
}

enum BasDanmakuElement: Equatable {
    case text(attributes: [String: Double])
    case button(attributes: [String: Double])
    case path(attributes: [String: Double])
}

struct BasDanmakuTransition: Equatable {
    var color: Int? = nil
}

struct BasDanmakuItem: Equatable {
    let content: String
    var color: Int = 0xFFFFFF
    var colorOverride: Int? = nil
    var isSelf: Bool = false
    var weight: Double = 0
    var userHash: String = ""
    var elements: [BasDanmakuElement] = []
    var transitions: [BasDanmakuTransition] = []
}

/// 非灰度（RGB 三通道不完全相等）视为彩色弹幕。
func isColorfulDanmaku(_ color: Int) -> Bool {
    let value = color & 0xFFFFFF
    let red = (value >> 16) & 0xFF
    let green = (value >> 8) & 0xFF
    let blue = value & 0xFF
    return !(red == green && green == blue)
}

private func basNumber(_ attributes: [String: Double], _ key: String, _ defaultValue: Double) -> Double {
    attributes[key] ?? defaultValue
}

func isColorfulBasDanmaku(_ item: BasDanmakuItem) -> Bool {
    if isColorfulDanmaku(item.colorOverride ?? item.color) { return true }
    for element in item.elements {
        switch element {
        case .text(let attributes):
            let color = item.colorOverride ?? Int(basNumber(attributes, "color", Double(0xFFFFFF)))
            if isColorfulDanmaku(color) { return true }
        case .button(let attributes):
            let textColor = item.colorOverride ?? Int(basNumber(attributes, "textColor", 0))
            if basNumber(attributes, "textAlpha", 1) > 0 && isColorfulDanmaku(textColor) { return true }
            if basNumber(attributes, "fillAlpha", 1) > 0 && isColorfulDanmaku(Int(basNumber(attributes, "fillColor", Double(0xFFFFFF)))) { return true }
        case .path(let attributes):
            let fillColor = item.colorOverride ?? Int(basNumber(attributes, "fillColor", Double(0xFFFFFF)))
            if basNumber(attributes, "fillAlpha", 1) > 0 && isColorfulDanmaku(fillColor) { return true }
            if basNumber(attributes, "borderWidth", 0) > 0 && basNumber(attributes, "borderAlpha", 1) > 0 && isColorfulDanmaku(Int(basNumber(attributes, "borderColor", 0))) { return true }
        }
    }
    if item.colorOverride == nil {
        for transition in item.transitions {
            if let color = transition.color, isColorfulDanmaku(color) { return true }
        }
    }
    return false
}

func shouldDisplayBasDanmaku(_ item: BasDanmakuItem, settings: BasDanmakuTypeFilterSettings, blockedMatchers: [DanmakuBlockRuleMatcher], weightFilterLevel: Int) -> Bool {
    if !settings.allowSpecial { return false }
    if weightFilterLevel > 0 && !item.isSelf && item.weight < Double(weightFilterLevel) { return false }
    if !settings.allowColorful && isColorfulBasDanmaku(item) { return false }
    return !blockedMatchers.contains { $0.matches(content: item.content, userHash: item.userHash) }
}