import Foundation

/// 上游 dynamic/components/DynamicAuthorDecoration.kt 的 Swift 对照：动态作者装饰卡可见性、粉丝等级编号显示与文本色解析。
struct DynamicDecorationInput: Equatable {
    var cardUrl: String = ""
    var name: String = ""
    var fanDisplayNumber: String = ""
    var fanColorHex: String? = nil
}

struct DynamicAuthorDecorationSpec: Equatable {
    var cardUrl: String
    var name: String
    var numberText: String?
    var textColor: AppRGBA
    var widthDp: Int = 80
    var heightDp: Int = 32
    var fontSize: Float = 11
}

private func parseHexColor(_ raw: String?) -> AppRGBA? {
    guard var hex = raw?.trimmingCharacters(in: .whitespacesAndNewlines) else { return nil }
    if hex.hasPrefix("#") { hex.removeFirst() }
    if hex.count == 8 { hex.removeLast(2) }
    guard hex.count == 6, let value = UInt32(hex, radix: 16) else { return nil }
    return AppRGBA(hex: value)
}

/// fan.color 优先；缺失或无效时回退主文字色（背景为表面色时保持可读）。
func resolveDynamicAuthorDecoration(_ input: DynamicDecorationInput, primaryTextColor: AppRGBA, surfaceColor: AppRGBA) -> DynamicAuthorDecorationSpec? {
    let cardUrl = input.cardUrl.trimmingCharacters(in: .whitespacesAndNewlines)
    if cardUrl.isEmpty { return nil }
    let number = input.fanDisplayNumber.trimmingCharacters(in: .whitespacesAndNewlines)
    var color = parseHexColor(input.fanColorHex) ?? primaryTextColor
    if color.contrastRatio(with: surfaceColor) < 3.0 { color = primaryTextColor }
    return DynamicAuthorDecorationSpec(cardUrl: cardUrl, name: input.name, numberText: number.isEmpty ? nil : number, textColor: color)
}

func shouldShowDynamicAuthorDecorationNumber(_ spec: DynamicAuthorDecorationSpec) -> Bool {
    guard let number = spec.numberText else { return false }
    return !number.isEmpty
}