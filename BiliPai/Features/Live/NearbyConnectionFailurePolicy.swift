import Foundation

/// 上游 nearby/NearbyConnectionFailure.kt 的 Swift 对照：附近设备连接失败分类文案（只输出已知分类，不回显异常文本、配对码/令牌/证书内容）。
enum NearbyConnectionStage: String, Equatable {
    case prepare = "PREPARE", connect = "CONNECT", handshake = "HANDSHAKE", confirm = "CONFIRM"
}

enum NearbyConnectionFailureKind: Equatable {
    case customHint(String)
    case permission
    case ssl
    case noRoute
    case refused
    case timeoutConnect
    case timeoutHandshake
    case timeoutConfirm
    case eof
    case badCode
    case prepareUnknown
    case connectUnknown
    case handshakeUnknown
    case confirmUnknown
}

func classifyNearbyConnectionFailure(kinds: [String], stage: NearbyConnectionStage, customHint: String? = nil) -> NearbyConnectionFailureKind {
    if let hint = customHint, !hint.isEmpty { return .customHint(hint) }
    let lowered = kinds.map { $0.lowercased() }
    func has(_ key: String) -> Bool { lowered.contains(key) }
    if has("security") { return .permission }
    if has("ssl") { return .ssl }
    if has("noroutetohost") { return .noRoute }
    if has("connect") { return .refused }
    if has("timeout") {
        switch stage { case .connect: return .timeoutConnect; case .handshake: return .timeoutHandshake; default: return .timeoutConfirm }
    }
    if has("eof") { return .eof }
    if has("illegalargument") && stage == .prepare { return .badCode }
    switch stage {
    case .prepare: return .prepareUnknown
    case .connect: return .connectUnknown
    case .handshake: return .handshakeUnknown
    case .confirm: return .confirmUnknown
    }
}

func nearbyConnectionFailureHint(_ kind: NearbyConnectionFailureKind) -> String {
    switch kind {
    case .customHint(let hint): return hint
    case .permission: return "局域网或附近设备权限未允许，请检查应用权限后重试"
    case .ssl: return "加密握手失败：请在对端重新生成配对码，或解除旧配对后重试"
    case .noRoute: return "设备地址不可达：手机与模拟器请先由手机生成配对码，再在模拟器发起连接"
    case .refused: return "连接被拒绝：请确认对端保持设备接力开启，地址和端口可访问"
    case .timeoutConnect: return "连接地址超时：请检查两端网络是否互通；手机通常不能直连模拟器默认地址"
    case .timeoutHandshake: return "加密握手超时：请检查对端是否仍开启接收"
    case .timeoutConfirm: return "等待对端确认超时：请保持对端前台，并确认配对或接续播放请求"
    case .eof: return "对端关闭了连接：请保持对端设备接力开启，重新连接后重试"
    case .badCode: return "配对码格式不正确：请使用另一台设备复制的完整配对码"
    case .prepareUnknown: return "无法准备设备身份或地址：请确认两端已开启接力并连接局域网"
    case .connectUnknown: return "无法连接对端地址：请检查网络、端口与对端状态后重试"
    case .handshakeUnknown: return "加密握手未完成：请重试或重新生成配对码"
    case .confirmUnknown: return "未收到对端确认：请保持对端前台后重试"
    }
}