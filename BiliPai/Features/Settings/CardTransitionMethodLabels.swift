import Foundation

/// 上游 CardTransitionMethodLabels.kt 的 Swift 对照：卡片转场方式设置与标签。
enum CardTransitionMethod: String, CaseIterable, Identifiable {
    case auto, official, oplusLegacy, vivoOneshot, xiaomiRounded, androidShared, standard
    var id: String { rawValue }

    var label: String {
        switch self {
        case .auto: return "自动"
        case .official: return "官方"
        case .oplusLegacy: return "OPPO 旧版"
        case .vivoOneshot: return "vivo 单次"
        case .xiaomiRounded: return "小米圆角"
        case .androidShared: return "Android Shared"
        case .standard: return "标准"
        }
    }
}

enum CardTransitionMethodLabels {
    static let settingID = "animation.card_transition_method"
}
