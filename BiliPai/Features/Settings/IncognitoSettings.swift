import SwiftUI

/// 无痕模式（适配上游 IncognitoModeTileService：不保存播放进度、不上报观看历史、不记录最近播放与搜索历史）
@MainActor
final class IncognitoSettings: ObservableObject {
    static let shared = IncognitoSettings()
    @Published var enabled: Bool { didSet { UserDefaults.standard.set(enabled, forKey: "bilipai.incognito") } }

    private init() {
        enabled = UserDefaults.standard.bool(forKey: "bilipai.incognito")
    }
}
