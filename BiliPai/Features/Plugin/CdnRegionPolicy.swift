import Foundation

/// 上游 plugin/CdnRegionPolicy.kt 的 Swift 对照：CDN 地区策略（22 个线路偏好与主机映射、按城市/省份/国家/海外/别名选择区域、自定义规则空值与正则校验、允许主机白名单改写）。
struct IpLocationSnapshotSpec: Equatable { var addr = ""; var country = ""; var province = ""; var city = ""; var isp = "" }
struct CdnRegionSelectionSpec: Equatable { var region: String; var hosts: [String]; var fallbackUsed: Bool }
struct CdnCustomRuleSpec: Equatable { var pattern: String = ""; var replacement: String = ""; var enabled: Bool = true }

let PLAYBACK_CDN_PREFERENCE_HOSTS: [String: String] = [
    "ali": "upos-sz-mirrorali.bilivideo.com",
    "alib": "upos-sz-mirroralib.bilivideo.com",
    "alio1": "upos-sz-mirroralio1.bilivideo.com",
    "cos": "upos-sz-mirrorcos.bilivideo.com",
    "cosb": "upos-sz-mirrorcosb.bilivideo.com",
    "coso1": "upos-sz-mirrorcoso1.bilivideo.com",
    "hw": "upos-sz-mirrorhw.bilivideo.com",
    "hwb": "upos-sz-mirrorhwb.bilivideo.com",
    "hwo1": "upos-sz-mirrorhwo1.bilivideo.com",
    "08c": "upos-sz-mirror08c.bilivideo.com",
    "08h": "upos-sz-mirror08h.bilivideo.com",
    "08ct": "upos-sz-mirror08ct.bilivideo.com",
    "tf_hw": "upos-tf-all-hw.bilivideo.com",
    "tf_tx": "upos-tf-all-tx.bilivideo.com",
    "akamai": "upos-hz-mirrorakam.akamaized.net",
    "cf1ov": "upos-sz-mirrorcf1ov.bilivideo.com",
    "aliov": "upos-sz-mirroraliov.bilivideo.com",
    "cosov": "upos-sz-mirrorcosov.bilivideo.com",
    "hwov": "upos-sz-mirrorhwov.bilivideo.com",
    "hk_bcache": "cn-hk-eq-bcache-01.bilivideo.com",
]

struct CdnCustomRuleValidationSpec: Equatable { var rule: CdnCustomRuleSpec; var error: String? }

func validateCdnCustomRuleSpec(_ rule: CdnCustomRuleSpec) -> String? {
    if !rule.enabled { return nil }
    if rule.pattern.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return "匹配表达式不能为空" }
    if rule.replacement.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return "替换内容不能为空" }
    do {
        _ = try NSRegularExpression(pattern: rule.pattern)
        return nil
    } catch {
        return "正则表达式无效：\(error.localizedDescription)"
    }
}

func validateCdnCustomRulesSpec(_ rules: [CdnCustomRuleSpec]) -> [CdnCustomRuleValidationSpec] {
    rules.map { CdnCustomRuleValidationSpec(rule: $0, error: validateCdnCustomRuleSpec($0)) }
}

func selectCdnRegionForLocationSpec(city: String, province: String, country: String, catalog: [String: [String]]) -> CdnRegionSelectionSpec {
    let available = catalog.filter { !$0.value.isEmpty }
    if available.isEmpty { return CdnRegionSelectionSpec(region: "", hosts: [], fallbackUsed: true) }
    for candidate in [city, province, country] where !candidate.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        if let hosts = available[candidate] {
            return CdnRegionSelectionSpec(region: candidate, hosts: hosts, fallbackUsed: false)
        }
    }
    let mainland: Set<String> = ["中国", "China", "CN"]
    if !country.isEmpty && !mainland.contains(country), let overseas = available["海外"] {
        return CdnRegionSelectionSpec(region: "海外", hosts: overseas, fallbackUsed: false)
    }
    return CdnRegionSelectionSpec(region: "", hosts: [], fallbackUsed: true)
}