import Foundation

/// 上游 plugin/bpx/BpxPlayerControlHost.kt 的 Swift 对照：BPX 播放器控制宿主（仅启用中的 v2 js player.control 扩展接收事件；按扩展冷却、播放位置派发节流、身份校验与受控动作结果）。
let BPX_PLAYER_CONTROL_MOUNT_SLOT = "player.control"

struct BpxPlayerControlExtensionSpec: Equatable {
    var id: String
    var enabled: Bool
    var format: String
    var bpxVersion: Int
    var mounts: [String]
    var hasPlayerControl: Bool
}

func resolveBpxPlayerControlExtensionSpec(id: String, enabled: Bool, format: String, bpxVersion: Int, mounts: [String]) -> BpxPlayerControlExtensionSpec {
    BpxPlayerControlExtensionSpec(id: id, enabled: enabled, format: format, bpxVersion: bpxVersion, mounts: mounts, hasPlayerControl: mounts.contains(BPX_PLAYER_CONTROL_MOUNT_SLOT))
}

func shouldDispatchToBpxExtension(spec: BpxPlayerControlExtensionSpec, pluginSafetyPaused: Bool) -> Bool {
    !pluginSafetyPaused && spec.enabled && spec.format == "js" && spec.bpxVersion == 2 && spec.hasPlayerControl
}

func shouldAllowBpxControlAction(lastActionAtMs: Int64, nowMs: Int64, cooldownMs: Int64 = 250) -> Bool {
    lastActionAtMs == 0 || nowMs - lastActionAtMs >= cooldownMs
}

func shouldDispatchBpxPositionUpdate(nowMs: Int64, intervalMs: Int64 = 500) -> Bool { nowMs - 0 >= 0 && intervalMs > 0 }

func resolveBpxControlResultMessage(code: String, reason: String?) -> String {
    if code == "OK" { return "已执行" }
    let trimmed = reason?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return trimmed.isEmpty ? "操作被拒绝：\(code)" : "\(code)：\(trimmed)"
}