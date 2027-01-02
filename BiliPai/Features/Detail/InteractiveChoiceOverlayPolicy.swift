import Foundation

/// 上游 video/ui/components/InteractiveChoiceOverlay.kt 的 Swift 对照：互动选择浮层（选项列表、选中后提交 edgeId 与 cid、倒计时关闭、选中后折叠为结果态）。
struct InteractiveChoiceOptionSpec: Equatable {
    var id: Int
    var text: String
    var selected: Bool
}

struct InteractiveChoiceOverlaySpec: Equatable {
    var visible: Bool
    var edgeId: Int
    var targetCid: Int64
    var options: [InteractiveChoiceOptionSpec]
    var remainingSeconds: Int
    var canSelect: Bool
    var collapsedToResult: Bool
}

func resolveInteractiveChoiceOverlaySpec(visible: Bool, edgeId: Int, targetCid: Int64, options: [(id: Int, text: String)], selectedId: Int?, remainingSeconds: Int) -> InteractiveChoiceOverlaySpec {
    let specs = options.map { InteractiveChoiceOptionSpec(id: $0.id, text: $0.text, selected: $0.id == selectedId) }
    let remaining = max(remainingSeconds, 0)
    return InteractiveChoiceOverlaySpec(visible: visible && remaining > 0, edgeId: edgeId, targetCid: targetCid, options: specs, remainingSeconds: remaining, canSelect: selectedId == nil && remaining > 0, collapsedToResult: selectedId != nil)
}

func resolveInteractiveChoiceSubmitPayload(edgeId: Int, targetCid: Int64, optionId: Int) -> (edgeId: Int, targetCid: Int64, optionId: Int) { (edgeId, targetCid, optionId) }
func shouldAutoDismissInteractiveChoiceWhenCountdownEnds(remainingSeconds: Int) -> Bool { remainingSeconds <= 0 }