import Foundation

/// 上游 profile/ProfileFusionImageRequest.kt 的 Swift 对照：头像融合视图可能进入 CPU 位图画布，图片请求全程禁用硬件位图。
enum ProfileFusionImageRequestPolicy {
    static let allowHardware = false
    static let memoryCacheCompatibleWithHardware = false
    static let preservesSourceAndCacheKeys = true

    static func shouldAllowHardwareImage() -> Bool { allowHardware }
    static func makeRequestOptions(source: String, cacheKey: String) -> (source: String, cacheKey: String, allowHardware: Bool) {
        (source: source, cacheKey: cacheKey, allowHardware: allowHardware)
    }
}