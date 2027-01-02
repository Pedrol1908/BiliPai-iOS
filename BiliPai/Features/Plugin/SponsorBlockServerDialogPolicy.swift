import Foundation

/// 上游 plugin/SponsorBlockServerDialog.kt 的 Swift 对照：空降服务器选择（主/备/自定义判定、官方节点合并与社区镜像过滤、副标题主机/区域拼接、排除主节点按只读+延迟排序取前 3 与节点元信息）。
struct SponsorBlockServerNodeSpec: Equatable {
    var baseUrl: String
    var hostLabel: String
    var region: String = ""
    var isPrimary: Bool = false
    var isReadOnly: Bool = false
    var providerName: String = ""
    var ipStack: String = ""
}

func sponsorBlockServerChoiceSpec(url: String, primaryUrl: String, backupUrl: String) -> String {
    if url == primaryUrl { return "PRIMARY" }
    if url == backupUrl { return "BACKUP" }
    return "CUSTOM"
}

func mergeSponsorBlockOfficialNodesSpec(builtinUrls: [String], catalog: [SponsorBlockServerNodeSpec]) -> [SponsorBlockServerNodeSpec] {
    let byUrl = Dictionary(catalog.map { ($0.baseUrl, $0) }, uniquingKeysWith: { first, _ in first })
    return builtinUrls.compactMap { url in byUrl[url] ?? SponsorBlockServerNodeSpec(baseUrl: url, hostLabel: url) }
}

func filterSponsorBlockCommunityMirrorsSpec(_ catalog: [SponsorBlockServerNodeSpec], primaryUrl: String, backupUrl: String) -> [SponsorBlockServerNodeSpec] {
    catalog.filter { $0.baseUrl != primaryUrl && $0.baseUrl != backupUrl }
}

func formatSponsorBlockServerSubtitleSpec(savedServer: String, primaryUrl: String, backupUrl: String, primaryLabel: String, backupLabel: String, catalogNode: SponsorBlockServerNodeSpec?) -> String {
    if savedServer == primaryUrl { return primaryLabel }
    if savedServer == backupUrl { return backupLabel }
    if let node = catalogNode {
        let host = node.hostLabel.isEmpty ? node.baseUrl : node.hostLabel
        return node.region.isEmpty ? host : "\(host) · \(node.region)"
    }
    var host = savedServer
    if host.hasPrefix("https://") { host = String(host.dropFirst(8)) }
    else if host.hasPrefix("http://") { host = String(host.dropFirst(7)) }
    if host.hasSuffix("/api") { host = String(host.dropLast(4)) }
    return host
}

func selectFastestFallbackSponsorServersSpec(primaryUrl: String, nodes: [SponsorBlockServerNodeSpec], latenciesMs: [String: Int64], maxCount: Int = 3) -> [String] {
    let normalizedPrimary = primaryUrl.hasSuffix("/") ? String(primaryUrl.dropLast()) : primaryUrl
    let reachable = nodes.compactMap { node -> (SponsorBlockServerNodeSpec, Int64)? in
        if node.baseUrl == normalizedPrimary { return nil }
        guard let latency = latenciesMs[node.baseUrl] else { return nil }
        return (node, latency)
    }
    if reachable.isEmpty || maxCount <= 0 { return [] }
    let ordered = reachable.sorted { a, b in
        let aReadOnly = a.0.isReadOnly ? 1 : 0
        let bReadOnly = b.0.isReadOnly ? 1 : 0
        if aReadOnly != bReadOnly { return aReadOnly < bReadOnly }
        return a.1 < b.1
    }
    var seen = Set<String>()
    var result: [String] = []
    for item in ordered where seen.insert(item.0.baseUrl).inserted {
        result.append(item.0.baseUrl)
        if result.count >= maxCount { break }
    }
    return result
}

func formatSponsorBlockServerNodeMetaSpec(node: SponsorBlockServerNodeSpec, mirrorLabel: String, readOnlyLabel: String, fallbackLabel: String?, routerStatusLabel: String?) -> String {
    var parts: [String] = []
    if !node.region.isEmpty { parts.append(node.region) }
    if !node.isPrimary { parts.append(mirrorLabel) }
    if node.isReadOnly { parts.append(readOnlyLabel) }
    if let fallback = fallbackLabel, !fallback.isEmpty { parts.append(fallback) }
    if let status = routerStatusLabel, !status.isEmpty { parts.append(status) }
    if node.ipStack.lowercased() == "ipv6" { parts.append("IPv6") }
    if !node.isPrimary && !node.providerName.isEmpty { parts.append(node.providerName) }
    return parts.joined(separator: " · ")
}