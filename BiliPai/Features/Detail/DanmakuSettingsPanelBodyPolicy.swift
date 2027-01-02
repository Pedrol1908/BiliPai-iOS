import Foundation

/// 上游 video/ui/components/DanmakuSettingsPanelBody.kt 的 Swift 对照：弹幕设置面板正文（固定标题与完成操作、仅设置内容滚动、玻璃与原生材质共用同一几何）。
struct DanmakuSettingsPanelBodySpec: Equatable {
    var title: String = "弹幕设置"
    var horizontalPaddingDp: Float = 14
    var headerMinHeightDp: Float = 48
    var contentScrolls: Bool = true
    var titleFixed: Bool = true
    var doneActionFixed: Bool = true
    var glassAndNativeShareGeometry: Bool = true
    var showsBackButton: Bool
}

func resolveDanmakuSettingsPanelBodySpec(title: String? = nil, hasBackAction: Bool) -> DanmakuSettingsPanelBodySpec {
    var spec = DanmakuSettingsPanelBodySpec(showsBackButton: hasBackAction)
    if let title = title?.trimmingCharacters(in: .whitespacesAndNewlines), !title.isEmpty { spec.title = title }
    return spec
}

func shouldScrollDanmakuSettingsHeader() -> Bool { false }