import Foundation

/// 上游 SsdpLocalNetworkPolicy.kt 的 Swift 对照：SSDP/DLNA 本地网络评分、候选绑定选择与发现消息判定。
struct SsdpLocalNetworkBinding: Equatable {
    let network: String?
    let networkInterface: String?
    let ipv4Address: String?
    let transportLabel: String
}

struct SsdpNetworkCandidate: Equatable {
    let network: String
    let ipv4Address: String?
    let networkInterface: String?
    let hasWifi: Bool
    let hasEthernet: Bool
    let hasVpn: Bool
    let notVpnCapability: Bool
}

enum SsdpLocalNetworkPolicy {
    static func scoreLocalNetwork(hasWifi: Bool, hasEthernet: Bool, hasVpn: Bool, notVpnCapability: Bool) -> Int {
        if !hasWifi && !hasEthernet { return -1 }
        var score = 0
        if hasWifi { score += 10 }
        if hasEthernet { score += 8 }
        if !hasVpn { score += 5 }
        if notVpnCapability { score += 3 }
        return score
    }

    static func resolveTransportLabel(hasWifi: Bool, hasEthernet: Bool, hasVpn: Bool) -> String {
        if hasWifi && hasVpn { return "wifi+vpn" }
        if hasWifi { return "wifi" }
        if hasEthernet && hasVpn { return "ethernet+vpn" }
        if hasEthernet { return "ethernet" }
        return "local"
    }

    static func resolveSsdpLocalNetworkBinding(candidates: [SsdpNetworkCandidate], activeNetwork: String? = nil) -> SsdpLocalNetworkBinding {
        var best: SsdpNetworkCandidate? = nil
        var bestScore = -1
        for candidate in candidates {
            let score = scoreLocalNetwork(hasWifi: candidate.hasWifi, hasEthernet: candidate.hasEthernet, hasVpn: candidate.hasVpn, notVpnCapability: candidate.notVpnCapability)
            if score > bestScore { bestScore = score; best = candidate }
        }
        guard let preferred = best, bestScore >= 0 else {
            return SsdpLocalNetworkBinding(network: activeNetwork, networkInterface: nil, ipv4Address: nil, transportLabel: "none")
        }
        return SsdpLocalNetworkBinding(network: preferred.network, networkInterface: preferred.networkInterface, ipv4Address: preferred.ipv4Address, transportLabel: resolveTransportLabel(hasWifi: preferred.hasWifi, hasEthernet: preferred.hasEthernet, hasVpn: preferred.hasVpn))
    }

    static func isUsableSsdpDiscoveryMessage(firstLine: String, nts: String) -> Bool {
        let line = firstLine.trimmingCharacters(in: .whitespacesAndNewlines)
        if line.lowercased().hasPrefix("http/1.") && line.contains("200") { return true }
        if line.lowercased().hasPrefix("notify") {
            let trimmed = nts.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty || trimmed.lowercased() == "ssdp:alive"
        }
        return false
    }
}