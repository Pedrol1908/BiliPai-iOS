import Foundation

/// 上游 nearby/NearbyDiscovery.kt 的 Swift 对照：附近设备 NSD 发现（仅提供候选地址，连接时仍须校验已配对 TLS 身份；候选用世代队列逐个解析；关闭停止发现）。
struct NearbyDiscoveryPeer: Equatable {
    var serviceName: String
    var deviceType: String
    var host: String
    var port: Int
    var pin: String
}

func resolveNearbyDiscoveryPeerKey(serviceName: String) -> String { serviceName }

func resolveNearbyDiscoveryFilter(ownPin: String, peerPin: String) -> Bool {
    !ownPin.isEmpty && peerPin != ownPin
}

func resolveNearbyDiscoveryNextGeneration(current: Int64) -> Int64 { current + 1 }

func resolveNearbyDiscoveryPeerList(peers: [String: NearbyDiscoveryPeer], latestGenerationByService: [String: Int64], generation: Int64) -> [NearbyDiscoveryPeer] {
    peers.keys.sorted().compactMap { key in
        guard let peer = peers[key] else { return nil }
        if let g = latestGenerationByService[key], g > generation { return nil }
        return peer
    }
}

func shouldVerifyNearbyPeerTlsIdentityBeforeConnect(isCandidate: Bool) -> Bool { isCandidate }
func shouldResolveNearbyCandidatesSerially() -> Bool { true }