import Foundation

/// 上游 cast/SsdpDiscovery.kt 的 Swift 对照：DLNA SSDP 发现（组播 239.255.255.250:1900、8s 超时、1.5s 重发 M-SEARCH、800ms 接收片、优选 Wi-Fi/以太网与组播锁）。
let SSDP_MULTICAST_ADDRESS = "239.255.255.250"
let SSDP_PORT = 1900
let SSDP_DEFAULT_TIMEOUT_MS: Int64 = 8000
let SSDP_RESEND_INTERVAL_MS: Int64 = 1500
let SSDP_RECEIVE_SLICE_MS: Int64 = 800

struct SsdpDiscoverySpec: Equatable {
    var address: String = SSDP_MULTICAST_ADDRESS
    var port: Int = SSDP_PORT
    var timeoutMs: Int64 = SSDP_DEFAULT_TIMEOUT_MS
    var resendIntervalMs: Int64 = SSDP_RESEND_INTERVAL_MS
    var receiveSliceMs: Int64 = SSDP_RECEIVE_SLICE_MS
    var prefersWifiOrEthernet: Bool = true
    var holdsMulticastLock: Bool = true
    var joinsMulticastGroup: Bool = true
}

func resolveSsdpDiscoverySpec() -> SsdpDiscoverySpec { SsdpDiscoverySpec() }

func shouldResendSsdpSearch(elapsedMs: Int64, lastSentMs: Int64) -> Bool { elapsedMs - lastSentMs >= SSDP_RESEND_INTERVAL_MS }

func resolveSsdpDeviceKey(usn: String, location: String) -> String {
    usn.isEmpty ? location.trimmingCharacters(in: .whitespacesAndNewlines) : usn.trimmingCharacters(in: .whitespacesAndNewlines)
}