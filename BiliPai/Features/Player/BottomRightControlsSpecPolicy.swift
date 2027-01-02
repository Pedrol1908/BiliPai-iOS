import Foundation

/// 上游 video/ui/overlay/BottomRightControls.kt 的 Swift 对照：横屏右下控制组（倍速/画质/比例三按钮、倍速与比例菜单互斥且各自再点收起、画质点击先收起两菜单、倍速菜单居中弹出与 TopStart 定位、比例菜单 TopEnd 定位）。
let BOTTOM_RIGHT_CONTROL_COUNT = 3

struct BottomRightControlsMenuActionSpec: Equatable {
    let showSpeedMenu: Bool
    let showRatioMenu: Bool
    let invokesQualityClick: Bool
}

func resolveBottomRightControlsMenuActionSpec(currentSpeedMenu: Bool, currentRatioMenu: Bool, clickedControl: String) -> BottomRightControlsMenuActionSpec {
    switch clickedControl {
    case "SPEED": return BottomRightControlsMenuActionSpec(showSpeedMenu: !currentSpeedMenu, showRatioMenu: false, invokesQualityClick: false)
    case "RATIO": return BottomRightControlsMenuActionSpec(showSpeedMenu: false, showRatioMenu: !currentRatioMenu, invokesQualityClick: false)
    case "QUALITY": return BottomRightControlsMenuActionSpec(showSpeedMenu: false, showRatioMenu: false, invokesQualityClick: true)
    default: return BottomRightControlsMenuActionSpec(showSpeedMenu: currentSpeedMenu, showRatioMenu: currentRatioMenu, invokesQualityClick: false)
    }
}

func resolveBottomRightControlsMenuAlignmentSpec(clickedControl: String) -> String {
    clickedControl == "RATIO" ? "TopEnd" : "TopStart"
}

func resolveBottomRightControlsSpeedMenuPlacementSpec() -> String {
    "CENTER"
}