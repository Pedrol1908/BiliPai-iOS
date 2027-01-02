import Foundation

/// 上游 login/OfficialQrAuthorizationViewModel.kt 的 Swift 对照：官方扫码授权（授权另一台设备绝不登录本机；检查/授权中/成功/失败状态；地点不同提示；取消旧请求）。
enum OfficialQrAuthorizationState: Equatable {
    case idle
    case loginRequired
    case checking
    case ready(type: String, accountName: String, mid: Int64, location: String?, locationDiffers: Bool)
    case authorizing
    case authorized(type: String)
    case failed(message: String)
}

func resolveOfficialQrAuthorizationReady(type: String, accountName: String, mid: Int64, deviceLocation: String?, currentLocation: String?) -> OfficialQrAuthorizationState {
    let device = deviceLocation?.trimmingCharacters(in: .whitespacesAndNewlines)
    let current = currentLocation?.trimmingCharacters(in: .whitespacesAndNewlines)
    let differs: Bool
    if let d = device, let c = current { differs = !d.isEmpty && !c.isEmpty && d != c } else { differs = false }
    return .ready(type: type, accountName: accountName, mid: max(mid, 0), location: device?.isEmpty == false ? device : nil, locationDiffers: differs)
}

func shouldCancelOfficialQrRequestOnNewRequest(hasActiveRequest: Bool) -> Bool { hasActiveRequest }
func shouldLogInCurrentDeviceAfterAuthorizingOtherDevice() -> Bool { false }
func resolveOfficialQrFailureMessage(_ raw: String?) -> String {
    let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return trimmed.isEmpty ? "授权失败，请重试" : trimmed
}