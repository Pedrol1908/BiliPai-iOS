import Foundation

/// 上游 settings/screen/CustomPushQrSheets.kt 的 Swift 对照：自定义推送二维码面板（二维码位图、复制链接、关闭、导航栏内边距与过期提示）。
struct CustomPushQrSheetSpec: Equatable {
    var visible: Bool
    var hasQrBitmap: Bool
    var payloadText: String
    var canCopy: Bool
    var canClose: Bool = true
    var expiresAtMillis: Int64?
    var appliesNavigationBarPadding: Bool = true
}

func resolveCustomPushQrSheetSpec(visible: Bool, hasQrBitmap: Bool, payloadText: String, expiresAtMillis: Int64?, nowMs: Int64) -> CustomPushQrSheetSpec {
    let expired = expiresAtMillis.map { $0 <= nowMs } ?? false
    return CustomPushQrSheetSpec(visible: visible, hasQrBitmap: hasQrBitmap, payloadText: payloadText, canCopy: !payloadText.isEmpty && !expired, expiresAtMillis: expiresAtMillis)
}

func shouldDismissCustomPushQrSheetOnExpire(expiresAtMillis: Int64?, nowMs: Int64) -> Bool {
    guard let expiresAtMillis = expiresAtMillis else { return false }
    return expiresAtMillis <= nowMs
}