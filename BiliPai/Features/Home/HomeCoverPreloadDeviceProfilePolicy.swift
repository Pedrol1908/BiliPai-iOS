import Foundation

/// 上游 home/HomeCoverPreloadDeviceProfile.kt 的 Swift 对照：首页封面预取设备/网络画像与远场预取门控。
struct HomeCoverPreloadDeviceProfile: Equatable {
    var isLowRamDevice: Bool = false
    var isMeteredNetwork: Bool = false
    var isSlowNetwork: Bool = false
}

/// 低端机、计费网络或慢速弱网（含慢速 Wi-Fi）时砍掉远场封面预取。
func canPrefetchFarHomeCover(profile: HomeCoverPreloadDeviceProfile) -> Bool {
    !profile.isLowRamDevice && !profile.isMeteredNetwork && !profile.isSlowNetwork
}

/// 默认网络变化时刷新计费状态：非计费网络才保留远场预取。
func updateHomeCoverProfileMeteredState(_ profile: HomeCoverPreloadDeviceProfile, isMetered: Bool) -> HomeCoverPreloadDeviceProfile {
    var copy = profile; copy.isMeteredNetwork = isMetered; return copy
}

/// 预取并发预算：可远场预取时 2 路，受限时仅近场 1 路。
func resolveHomeCoverPreloadConcurrency(profile: HomeCoverPreloadDeviceProfile) -> Int {
    canPrefetchFarHomeCover(profile: profile) ? 2 : 1
}

func resolveHomeCoverPreloadDistance(profile: HomeCoverPreloadDeviceProfile, nearDistance: Int = 2, farDistance: Int = 6) -> Int {
    canPrefetchFarHomeCover(profile: profile) ? max(farDistance, nearDistance) : max(nearDistance, 0)
}