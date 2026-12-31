import Foundation

/// 上游 OfficialVideoCardTransitionPolicy.kt 的 Swift 对照：系统共享元素元数据解析、返回动画类型与返回计划。
struct OfficialVideoCardReturnPlan: Equatable {
    let backAnimType: String?
    let useSourceBounds: Bool
    let updateRadius: Bool
    let updateEffects: Bool
}

enum OfficialVideoCardTransitionPolicy {
    static func officialBoundsUseWindowCoordinates(metadata: String?) -> Bool {
        guard let metadata else { return false }
        let token = metadata.split(separator: "|", omittingEmptySubsequences: false).dropFirst().first?.trimmingCharacters(in: .whitespacesAndNewlines)
        if token?.uppercased() == "WINDOW" { return true }
        if token?.uppercased() == "SCREEN" { return false }
        return metadata.uppercased().contains("WINDOW")
    }

    static func supportsOfficialBackType(metadata: String?, type: String) -> Bool {
        guard let metadata else { return false }
        let names = metadata.split(separator: "|", omittingEmptySubsequences: false).dropFirst().first?.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) } ?? []
        let declared = names.filter { $0.hasPrefix("VIEW_ANIM_") }
        return declared.isEmpty || declared.contains(type)
    }

    static func resolveOfficialReturnAnimType(metadata: String?, motionEnabled: Bool, sourceAvailable: Bool) -> String? {
        let preferred: [String]
        if !motionEnabled { preferred = ["VIEW_ANIM_NONE", "VIEW_ANIM_FOLLOW_SYSTEM"] }
        else if !sourceAvailable { preferred = ["VIEW_ANIM_FOLLOW_SYSTEM", "VIEW_ANIM_FADE_OUT", "VIEW_ANIM_EXPLODE_OUT", "VIEW_ANIM_NONE"] }
        else { preferred = ["VIEW_ANIM_DEFAULT"] }
        return preferred.first { supportsOfficialBackType(metadata: metadata, type: $0) }
    }

    static func resolveOfficialVideoCardReturnPlan(metadata: String?, oplusSdkWindow: Bool, preparingToFinish: Bool, motionEnabled: Bool, sourceAvailable: Bool) -> OfficialVideoCardReturnPlan? {
        if !preparingToFinish { return nil }
        let useSource = motionEnabled && sourceAvailable
        return OfficialVideoCardReturnPlan(backAnimType: resolveOfficialReturnAnimType(metadata: metadata, motionEnabled: motionEnabled, sourceAvailable: sourceAvailable), useSourceBounds: useSource, updateRadius: useSource && !oplusSdkWindow, updateEffects: !oplusSdkWindow)
    }
}