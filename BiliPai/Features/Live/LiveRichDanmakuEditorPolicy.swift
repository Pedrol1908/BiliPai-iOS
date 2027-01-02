import Foundation

/// 上游 live/components/LiveRichDanmakuEditor.kt 的 Swift 对照：直播富文本弹幕编辑器（表情图 span、@ 提及、字数上限、选区替换与 IME 输入）。
struct LiveRichDanmakuSpanSpec: Equatable {
    var text: String
    var isEmote: Bool
}

struct LiveRichDanmakuEditorSpec: Equatable {
    var spans: [LiveRichDanmakuSpanSpec]
    var plainText: String
    var characterCount: Int
    var maxLength: Int = 30
    var canSend: Bool
    var supportsImeComposition: Bool = true
}

func resolveLiveRichDanmakuEditorSpec(draft: String, spans: [LiveRichDanmakuSpanSpec]) -> LiveRichDanmakuEditorSpec {
    let plain = spans.map { $0.text }.joined()
    let count = plain.count
    return LiveRichDanmakuEditorSpec(spans: spans, plainText: plain, characterCount: count, canSend: count > 0 && count <= 30)
}

func shouldRejectLiveDanmakuDraftOverLimit(_ spec: LiveRichDanmakuEditorSpec) -> Bool { spec.characterCount > spec.maxLength }