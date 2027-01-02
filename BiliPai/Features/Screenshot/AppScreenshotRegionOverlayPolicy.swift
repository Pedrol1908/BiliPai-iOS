import Foundation

/// 上游 screenshot/AppScreenshotRegionOverlay.kt 的 Swift 对照：截图区域选择遮罩（可调选区下预览尺寸变化清空选区与拖拽起点；拖拽命中 24dp 阈值区分新建与八向调整；选区尺寸过小不视为拖拽命中且不显手柄；选区映射到原图 cropRect 并回调；无选区时 0.34 黑幕，有选区时 0.40 四块遮罩加 2dp 白虚线边框 18/10 虚线段与 4dp 半径 8 个手柄；顶部提示条 0.54 黑底、16/12 边距；底部取消/保存各权重 1、中间 0.08 权重占位、间距 12、导航栏内边距；保存需 cropRect 非空且非保存中，保存中禁止起拖）。
let SCREENSHOT_REGION_SCRIM_NO_SELECTION_ALPHA: Float = 0.34
let SCREENSHOT_REGION_SCRIM_ALPHA: Float = 0.40
let SCREENSHOT_REGION_BORDER_WIDTH_DP: Float = 2
let SCREENSHOT_REGION_DASH_ON: Float = 18
let SCREENSHOT_REGION_DASH_OFF: Float = 10
let SCREENSHOT_REGION_HANDLE_RADIUS_DP: Float = 4
let SCREENSHOT_REGION_DRAG_HIT_DP: Float = 24
let SCREENSHOT_REGION_CONTROLS_BG_ALPHA: Float = 0.54
let SCREENSHOT_REGION_CONTROLS_HORIZONTAL_PADDING_DP: Float = 16
let SCREENSHOT_REGION_CONTROLS_VERTICAL_PADDING_DP: Float = 12
let SCREENSHOT_REGION_TEXT_HORIZONTAL_PADDING_DP: Float = 16
let SCREENSHOT_REGION_TEXT_VERTICAL_PADDING_DP: Float = 10
let SCREENSHOT_REGION_BOTTOM_PADDING_DP: Float = 16
let SCREENSHOT_REGION_BUTTON_SPACING_DP: Float = 12
let SCREENSHOT_REGION_BUTTON_CANCEL_WEIGHT: Float = 1
let SCREENSHOT_REGION_BUTTON_SPACER_WEIGHT: Float = 0.08
let SCREENSHOT_REGION_BUTTON_SAVE_WEIGHT: Float = 1
let SCREENSHOT_REGION_HINT_RESOURCE = "w15_scr_region_hint"
let SCREENSHOT_REGION_CANCEL_RESOURCE = "w15_cancel"
let SCREENSHOT_REGION_SAVE_RESOURCE = "w15_save"
let SCREENSHOT_REGION_SAVING_RESOURCE = "w15_saving_no_dots"

enum ScreenshotRegionDragTargetSpec: String {
    case newSelection = "NEW"
    case move
    case topLeft
    case topRight
    case bottomLeft
    case bottomRight
    case top
    case bottom
    case left
    case right
}

func shouldClearScreenshotSelectionOnResizeSpec(adjustableSelection: Bool, previewWidthChanged: Bool) -> Bool {
    adjustableSelection && previewWidthChanged
}

func resolveScreenshotDragTargetSpec(adjustableSelection: Bool, hasLargeEnoughPrevious: Bool, hitWithin24Dp: Bool) -> String {
    guard adjustableSelection, hasLargeEnoughPrevious, hitWithin24Dp else { return "NEW" }
    return "adjust"
}

func canStartScreenshotDragSpec(saving: Bool) -> Bool {
    !saving
}

func shouldShowScreenshotSelectionHandlesSpec(adjustableSelection: Bool, selectionLargeEnough: Bool) -> Bool {
    adjustableSelection && selectionLargeEnough
}

func canSaveScreenshotRegionSpec(hasCropRect: Bool, saving: Bool) -> Bool {
    hasCropRect && !saving
}

func resolveScreenshotSaveLabelResourceSpec(saving: Bool) -> String {
    saving ? SCREENSHOT_REGION_SAVING_RESOURCE : SCREENSHOT_REGION_SAVE_RESOURCE
}

func resolveScreenshotScrimAlphaSpec(hasSelection: Bool) -> Float {
    hasSelection ? SCREENSHOT_REGION_SCRIM_ALPHA : SCREENSHOT_REGION_SCRIM_NO_SELECTION_ALPHA
}

func resolveScreenshotScrimRectsSpec(width: Float, height: Float, left: Float, top: Float, right: Float, bottom: Float) -> [(x: Float, y: Float, w: Float, h: Float)] {
    [
        (0, 0, width, top),
        (0, bottom, width, height - bottom),
        (0, top, left, bottom - top),
        (right, top, width - right, bottom - top)
    ]
}

func resolveScreenshotHandleCentersSpec(left: Float, top: Float, right: Float, bottom: Float) -> [(x: Float, y: Float)] {
    [
        (left, top), (right, top), (left, bottom), (right, bottom),
        ((left + right) / 2, top), ((left + right) / 2, bottom),
        (left, (top + bottom) / 2), (right, (top + bottom) / 2)
    ]
}