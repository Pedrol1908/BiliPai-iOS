import Foundation

/// 上游 plugin/bpx/BpxVideoDetailSlots.kt 的 Swift 对照：BPX 详情槽位（回调最多 12 轮、callback action/payload/turn 结构、秒标签 mm:ss 与行内 Markdown 四类正则：链接/加粗/代码/裸 URL、三级标题 17/16/15sp）。
let MAX_BPX_CALLBACK_TURNS = 12
let BPX_INLINE_MARKDOWN_PATTERN = "(\\[([^\\]\\n]+)\\]\\((https?://[^\\s)]+)\\))|(\\*\\*([^*\\n]+)\\*\\*)|(`([^`\\n]+)`)|(https?://[^\\s<>\"'()\\]，。；！）)】]+)"

func formatBpxSecondsLabelSpec(_ sec: Double) -> String {
    let total = max(Int(sec.rounded()), 0)
    return String(format: "%02d:%02d", total / 60, total % 60)
}

func resolveBpxMarkdownHeadingSpec(line: String) -> (prefix: String, fontSizeSp: Int)? {
    let trimmed = line.drop(while: { $0 == " " })
    if trimmed.hasPrefix("### ") { return ("### ", 15) }
    if trimmed.hasPrefix("## ") { return ("## ", 16) }
    if trimmed.hasPrefix("# ") { return ("# ", 17) }
    return nil
}

struct BpxCallbackPayloadSpec: Equatable { var action: String; var payload: String?; var turn: Int }

func resolveBpxCallbackPayloadSpec(action: String, payload: String?, turn: Int) -> BpxCallbackPayloadSpec {
    BpxCallbackPayloadSpec(action: action, payload: payload, turn: max(turn, 0))
}

func canContinueBpxCallbackTurnsSpec(currentTurn: Int) -> Bool { currentTurn < MAX_BPX_CALLBACK_TURNS }