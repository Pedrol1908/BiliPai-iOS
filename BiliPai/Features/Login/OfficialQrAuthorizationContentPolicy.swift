import Foundation

/// 上游 login/OfficialQrAuthorizationContent.kt 的 Swift 对照：官方扫码授权内容（空闲/需登录/检查中/二维码/授权中/已授权/失败分支、方形二维码比例、重试与取消）。
struct OfficialQrAuthorizationContentSpec: Equatable {
    var stateKind: String
    var showsQrImage: Bool
    var showsLoading: Bool
    var showsRetry: Bool
    var showsErrorDialog: Bool
    var errorMessage: String?
    var qrAspectRatioSquare: Bool = true
    var canCancel: Bool
}

func resolveOfficialQrAuthorizationContentSpec(stateKind: String, errorMessage: String?, hasQrPayload: Bool) -> OfficialQrAuthorizationContentSpec {
    let trimmed = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let showQr = stateKind == "READY" && hasQrPayload
    let loading = stateKind == "CHECKING" || stateKind == "AUTHORIZING"
    return OfficialQrAuthorizationContentSpec(stateKind: stateKind, showsQrImage: showQr, showsLoading: loading, showsRetry: stateKind == "FAILED" || stateKind == "LOGIN_REQUIRED", showsErrorDialog: stateKind == "FAILED" && !trimmed.isEmpty, errorMessage: trimmed.isEmpty ? nil : trimmed, canCancel: stateKind != "AUTHORIZED")
}

func shouldDismissOfficialQrContentAfterAuthorization(stateKind: String) -> Bool { stateKind == "AUTHORIZED" }