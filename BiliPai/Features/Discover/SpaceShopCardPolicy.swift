import Foundation

/// 上游 space/SpaceShopCard.kt 的 Swift 对照：空间商品卡片标题/标签/价格可见性、6dp 圆角与外部 Web 跳转门控。
struct SpaceShopProductInput: Equatable {
    var title: String = ""
    var cover: String = ""
    var labels: String = ""
    var price: String = ""
    var url: String = ""
}

struct SpaceShopCardSpec: Equatable {
    var targetUrl: String?
    var enabled: Bool
    var title: String
    var labelsVisible: Bool
    var priceVisible: Bool
    var cornerRadiusDp: Int = 6
    var coverAspectRatio: Float = 1
    var titleMaxLines: Int = 2
}

func resolveSpaceShopProductUrl(_ raw: String) -> String? {
    let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return nil }
    if trimmed.lowercased().hasPrefix("http://") || trimmed.lowercased().hasPrefix("https://") { return trimmed }
    return "https://" + trimmed
}

func resolveSpaceShopCardSpec(product: SpaceShopProductInput, containerMotionEnabled: Bool, shouldOpenWebExternally: Bool) -> SpaceShopCardSpec {
    let target = resolveSpaceShopProductUrl(product.url)
    let title = product.title.trimmingCharacters(in: .whitespacesAndNewlines)
    return SpaceShopCardSpec(targetUrl: target, enabled: target != nil, title: title.isEmpty ? product.title : title, labelsVisible: !product.labels.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, priceVisible: !product.price.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
}

func shouldAnimateSpaceShopContainer(containerMotionEnabled: Bool, hasTargetUrl: Bool, shouldOpenWebExternally: Bool) -> Bool {
    containerMotionEnabled && hasTargetUrl && !shouldOpenWebExternally
}