import Foundation

/// 上游 SsdpDevicePresentationPolicy.kt 的 Swift 对照：SSDP 设备广告偏好与可见设备展示信息。
struct SsdpDevice: Equatable { let location: String; let st: String; let server: String }
struct SsdpDeviceProfile: Equatable { let friendlyName: String; let modelName: String?; let avTransportEndpoint: String? }
struct VisibleSsdpDevice: Equatable { let device: SsdpDevice; let title: String; let subtitle: String }

enum SsdpDevicePresentationPolicy {
    static func isRendererAdvertisement(_ device: SsdpDevice) -> Bool {
        device.st.lowercased().contains(":device:mediarenderer:") || device.st.lowercased().contains(":service:avtransport:")
    }

    static func preferDeviceAdvertisement(previous: SsdpDevice?, incoming: SsdpDevice) -> SsdpDevice {
        if previous == nil { return incoming }
        if let previous, !isRendererAdvertisement(previous) && isRendererAdvertisement(incoming) { return incoming }
        return previous ?? incoming
    }

    static func resolveVisibleDevices(ssdpDevices: [SsdpDevice], profiles: [String: SsdpDeviceProfile]) -> [VisibleSsdpDevice] {
        var seen = Set<String>()
        var result: [VisibleSsdpDevice] = []
        for device in ssdpDevices where seen.insert(device.location).inserted {
            guard let profile = profiles[device.location] else {
                guard isRendererAdvertisement(device) else { continue }
                let host = URLComponents(string: device.location)?.host ?? device.location
                result.append(VisibleSsdpDevice(device: device, title: "DLNA 设备 · \(host)", subtitle: "设备信息暂不可用，点击时重试"))
                continue
            }
            guard profile.avTransportEndpoint != nil else { continue }
            let title = profile.friendlyName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? (device.server.isEmpty ? "DLNA Device" : device.server) : profile.friendlyName
            let model = profile.modelName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            let suffix = device.st.split(separator: ":").last.map(String.init) ?? ""
            let subtitle = !model.isEmpty ? profile.modelName ?? "" : (!suffix.isEmpty ? suffix : device.location)
            result.append(VisibleSsdpDevice(device: device, title: title, subtitle: subtitle))
        }
        return result
    }
}