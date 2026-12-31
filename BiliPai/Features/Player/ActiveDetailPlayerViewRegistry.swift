import Foundation

/// 上游 ActiveDetailPlayerViewRegistry.kt 的 Swift 对照：主线程弱引用当前详情播放器视图。
private final class WeakPlayerViewBox { weak var value: AnyObject?; init(_ value: AnyObject) { self.value = value } }

final class ActiveDetailPlayerViewRegistry {
    static let shared = ActiveDetailPlayerViewRegistry()
    private var activeRef: WeakPlayerViewBox?
    private init() {}

    func bind(_ view: AnyObject?) { activeRef = view.map { WeakPlayerViewBox($0) } }
    func unbind(_ view: AnyObject?) {
        if view == nil || activeRef?.value === view { activeRef = nil }
    }
    func current() -> AnyObject? { activeRef?.value }
}