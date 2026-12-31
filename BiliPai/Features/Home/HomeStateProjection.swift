import Foundation
import Combine

/// 上游 HomeStateProjection.kt 的 Swift 对照：首页字段的同步只读投影。
/// selector 仅做无副作用的字段/Map 读取；value 直接取当前总状态，订阅时仅在值变化时回调。
final class HomeStateProjection<S, T: Equatable> {
    private let source: AnyPublisher<S, Never>
    private let currentValue: () -> S
    private let selector: (S) -> T

    init(source: AnyPublisher<S, Never>, currentValue: @escaping () -> S, selector: @escaping (S) -> T) {
        self.source = source
        self.currentValue = currentValue
        self.selector = selector
    }

    var value: T { selector(currentValue()) }
    var replayCache: [T] { [value] }

    func collect(collector: @escaping (T) -> Void) -> AnyCancellable {
        var emitted = false
        var previous: T? = nil
        return source.sink { [selector] value in
            let selected = selector(value)
            if !emitted || selected != previous {
                emitted = true
                previous = selected
                collector(selected)
            }
        }
    }
}