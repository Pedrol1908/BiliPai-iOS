import Foundation

/// 上游 settings/AiSkillSettingsComponents.kt 的 Swift 对照：AI 技能设置组件（技能列表、启停、参数 schema 展示、安装/卸载与错误态）。
struct AiSkillItemSpec: Equatable {
    var id: String
    var name: String
    var version: String
    var enabled: Bool
    var installed: Bool
    var toolCount: Int
}

struct AiSkillSettingsSpec: Equatable {
    var skills: [AiSkillItemSpec]
    var isLoading: Bool
    var error: String?
    var canInstall: Bool = true
    var canRefresh: Bool
}

func resolveAiSkillSettingsSpec(skills: [(id: String, name: String, version: String, enabled: Bool, installed: Bool, toolCount: Int)], isLoading: Bool, errorMessage: String?) -> AiSkillSettingsSpec {
    let specs = skills.map { AiSkillItemSpec(id: $0.id, name: $0.name, version: $0.version, enabled: $0.enabled, installed: $0.installed, toolCount: $0.toolCount) }
    let trimmed = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return AiSkillSettingsSpec(skills: specs, isLoading: isLoading, error: trimmed.isEmpty ? nil : trimmed, canRefresh: !isLoading)
}

func resolveAiSkillToggle(skills: [AiSkillItemSpec], skillId: String, enabled: Bool) -> [AiSkillItemSpec] {
    skills.map { skill in
        guard skill.id == skillId else { return skill }
        var next = skill
        next.enabled = enabled && skill.installed
        return next
    }
}

func shouldAllowAiSkillUninstall(skill: AiSkillItemSpec) -> Bool { skill.installed && !skill.enabled }