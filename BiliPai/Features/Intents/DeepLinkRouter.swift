import SwiftUI

/// 快捷指令 / 深链路由状态：App Intent 写入待处理动作，RootTabView 消费后打开对应页面
@MainActor
final class DeepLinkRouter: ObservableObject {
    static let shared = DeepLinkRouter()
    @Published var selectedTab: Int?
    @Published var searchKeyword: String?
    @Published var openBVID: String?
    @Published var showWatchLater = false

    private init() {}
}
