import Foundation
import Combine

struct AppTabItem: Identifiable, Equatable {
    let id: Int
    let title: String
    let icon: String
}

/// 底部导航栏自定义（对齐上游 BottomBarSettingsScreen：显示/隐藏各 Tab，至少保留 1 个）
final class TabBarSettings: ObservableObject {
    static let shared = TabBarSettings()
    static let allTabs: [AppTabItem] = [
        AppTabItem(id: 0, title: "首页", icon: "house.fill"),
        AppTabItem(id: 1, title: "直播", icon: "antenna.radiowaves.left.and.right"),
        AppTabItem(id: 2, title: "番剧", icon: "tv.fill"),
        AppTabItem(id: 3, title: "动态", icon: "bolt.horizontal.fill"),
        AppTabItem(id: 4, title: "我的", icon: "person.crop.circle.fill")
    ]

    @Published private(set) var hiddenTabs: Set<Int> = []
    private let key = "bilipai.tabbar.hidden"

    private init() {
        hiddenTabs = Set((UserDefaults.standard.array(forKey: key) as? [Int]) ?? [])
        _ = NotificationCenter.default.addObserver(forName: .settingsBackupRestored, object: nil, queue: .main) { [weak self] _ in
            self?.reload()
        }
    }

    func isVisible(_ id: Int) -> Bool { !hiddenTabs.contains(id) }

    func setVisible(_ id: Int, visible: Bool) {
        if visible {
            hiddenTabs.remove(id)
        } else {
            guard hiddenTabs.count < Self.allTabs.count - 1 else { return }
            hiddenTabs.insert(id)
        }
        save()
    }

    func reload() {
        hiddenTabs = Set((UserDefaults.standard.array(forKey: key) as? [Int]) ?? [])
        if hiddenTabs.count >= Self.allTabs.count { hiddenTabs = [] }
    }

    private func save() {
        UserDefaults.standard.set(Array(hiddenTabs), forKey: key)
    }
}
