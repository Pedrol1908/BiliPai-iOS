import Foundation

/// 上游 video/annotation/VideoFrameAnnotationSheet.kt 的 Swift 对照：暂停画面批注弹层（打开按 draft.imageUri 在 IO 线程解码源位图，失败得空并结束加载；位图变更时旧位图回收；状态：笔画列表与实时点列表按图片 URI 归零、默认画笔色由 defaultAnnotationColorArgb 提供、默认线宽比 0.011、橡皮擦开关；笔压感动态线宽与触控输入区分手写笔/触摸，手写笔侧键可切换橡皮；支持多色圈画、撤销、清空、高清合成保存到相册（文件名 buildScreenshotFileName / saveScreenshotToGalleryUri）并可按时间戳写入私有笔记（formatVideoNoteTimestamp）；保存中与加载中门控按钮；关闭时释放资源）。
let ANNOTATION_DEFAULT_WIDTH_RATIO: Float = 0.011
let ANNOTATION_POINTS_ZERO: Int = 0

func resolveAnnotationDefaultWidthRatioSpec() -> Float {
    ANNOTATION_DEFAULT_WIDTH_RATIO
}

func shouldDecodeAnnotationBitmapSpec(draftImageUri: String) -> Bool {
    !draftImageUri.isEmpty
}

func resolveAnnotationInitialStateSpec() -> (loading: Bool, saving: Bool, savedUri: String?, eraserEnabled: Bool) {
    (true, false, nil, false)
}

func resolveAnnotationImageLoadFailureSpec() -> (bitmapPresent: Bool, loading: Bool) {
    (false, false)
}

func shouldRecycleAnnotationBitmapOnDisposeSpec() -> Bool {
    true
}

func shouldClearAnnotationStrokesOnImageChangeSpec(imageUriChanged: Bool) -> Bool {
    imageUriChanged
}

func resolveAnnotationUndoActionSpec(strokeCount: Int) -> Int {
    max(strokeCount - 1, 0)
}

func resolveAnnotationClearActionSpec() -> Int {
    0
}

func shouldEnableAnnotationSaveSpec(hasSourceBitmap: Bool, saving: Bool) -> Bool {
    hasSourceBitmap && !saving
}

func shouldEnableAnnotationAddToNoteSpec(hasSourceBitmap: Bool, saving: Bool, hasCallback: Bool) -> Bool {
    hasSourceBitmap && !saving && hasCallback
}

func resolveAnnotationStrokeColorKindSpec(eraserEnabled: Bool) -> String {
    eraserEnabled ? "eraser" : "ink"
}

func shouldCommitAnnotationStrokeSpec(pointCount: Int) -> Bool {
    pointCount > 1
}

func resolveAnnotationLeaveConfirmSpec(strokeCount: Int) -> Bool {
    strokeCount > 0
}

func resolveAnnotationTimestampMsSpec(positionMs: Int64) -> Int64 {
    max(positionMs, 0)
}

func shouldRecycleAnnotationSourceOnImageChangeSpec(imageUriChanged: Bool) -> Bool {
    imageUriChanged
}

func resolveAnnotationPressureWidthSpec(baseWidth: Float, pressure: Float) -> Float {
    let clamped = min(max(pressure, 0), 1)
    return baseWidth * (0.4 + 0.6 * clamped)
}

func resolveAnnotationToolKindSpec(stylusActive: Bool, stylusSideButton: Bool, eraserEnabled: Bool) -> String {
    if eraserEnabled || (stylusActive && stylusSideButton) { return "eraser" }
    return "stroke"
}

func shouldShowAnnotationLoadingSpec(loading: Bool) -> Bool {
    loading
}

func shouldDismissAnnotationSheetSpec(saving: Bool) -> Bool {
    !saving
}