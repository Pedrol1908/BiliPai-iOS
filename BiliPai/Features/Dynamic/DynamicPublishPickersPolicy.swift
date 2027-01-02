import Foundation

/// 上游 dynamic/components/DynamicPublishPickers.kt 的 Swift 对照：动态发布选择器（最多 9 图、选中/移除、相册与相机入口、重排与 IME 内边距）。
let DYNAMIC_PUBLISH_MAX_IMAGES = 9

struct DynamicPublishPickersSpec: Equatable {
    var selectedUris: [String]
    var canAddMore: Bool
    var canRemove: Bool
    var canReorder: Bool
    var maxImages: Int = DYNAMIC_PUBLISH_MAX_IMAGES
    var appliesImePadding: Bool = true
}

func resolveDynamicPublishPickersSpec(selectedUris: [String]) -> DynamicPublishPickersSpec {
    let count = selectedUris.count
    return DynamicPublishPickersSpec(selectedUris: selectedUris, canAddMore: count < DYNAMIC_PUBLISH_MAX_IMAGES, canRemove: count > 0, canReorder: count > 1)
}

func resolveDynamicPublishRemove(selectedUris: [String], removing index: Int) -> [String] {
    guard selectedUris.indices.contains(index) else { return selectedUris }
    var next = selectedUris
    next.remove(at: index)
    return next
}

func resolveDynamicPublishAdd(selectedUris: [String], adding uris: [String]) -> [String] {
    Array((selectedUris + uris).prefix(DYNAMIC_PUBLISH_MAX_IMAGES))
}