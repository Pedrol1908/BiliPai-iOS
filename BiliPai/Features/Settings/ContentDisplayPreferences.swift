import Foundation
import Combine

/// 内容显示偏好（适配上游 ContentDisplayPreferences：控制卡片与详情页各区块显示）
final class ContentDisplayPreferences: ObservableObject {
    static let shared = ContentDisplayPreferences()

    @Published var showUpName: Bool { didSet { UserDefaults.standard.set(showUpName, forKey: "bilipai.display.upName") } }
    @Published var showViewCount: Bool { didSet { UserDefaults.standard.set(showViewCount, forKey: "bilipai.display.viewCount") } }
    @Published var showDuration: Bool { didSet { UserDefaults.standard.set(showDuration, forKey: "bilipai.display.duration") } }
    @Published var showAiSummary: Bool { didSet { UserDefaults.standard.set(showAiSummary, forKey: "bilipai.display.aiSummary") } }
    @Published var showVideoNotes: Bool { didSet { UserDefaults.standard.set(showVideoNotes, forKey: "bilipai.display.videoNotes") } }
    @Published var showComments: Bool { didSet { UserDefaults.standard.set(showComments, forKey: "bilipai.display.comments") } }

    private init() {
        let u = UserDefaults.standard
        showUpName = u.object(forKey: "bilipai.display.upName") as? Bool ?? true
        showViewCount = u.object(forKey: "bilipai.display.viewCount") as? Bool ?? true
        showDuration = u.object(forKey: "bilipai.display.duration") as? Bool ?? true
        showAiSummary = u.object(forKey: "bilipai.display.aiSummary") as? Bool ?? true
        showVideoNotes = u.object(forKey: "bilipai.display.videoNotes") as? Bool ?? true
        showComments = u.object(forKey: "bilipai.display.comments") as? Bool ?? true
        _ = NotificationCenter.default.addObserver(forName: .settingsBackupRestored, object: nil, queue: .main) { [weak self] _ in
            self?.reload()
        }
    }

    func reload() {
        let u = UserDefaults.standard
        showUpName = u.object(forKey: "bilipai.display.upName") as? Bool ?? true
        showViewCount = u.object(forKey: "bilipai.display.viewCount") as? Bool ?? true
        showDuration = u.object(forKey: "bilipai.display.duration") as? Bool ?? true
        showAiSummary = u.object(forKey: "bilipai.display.aiSummary") as? Bool ?? true
        showVideoNotes = u.object(forKey: "bilipai.display.videoNotes") as? Bool ?? true
        showComments = u.object(forKey: "bilipai.display.comments") as? Bool ?? true
    }
}
