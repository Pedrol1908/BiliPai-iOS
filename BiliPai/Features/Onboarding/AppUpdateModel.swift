import Foundation
import SwiftUI

/// 应用更新检查（对齐上游 AppUpdateAutoCheckGate：手动检查 GitHub 最新 Release 并比较当前版本）
@MainActor
final class AppUpdateModel: ObservableObject {
    @Published private(set) var checking = false
    @Published private(set) var result: String?
    @Published private(set) var latestURL: URL?

    var currentVersion: String {
        (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String) ?? "1.0"
    }

    /// 同一进程内自动检查更新只执行一次（对齐上游 AppUpdateAutoCheckGate）。
    func autoCheckIfNeeded() async {
        guard AppUpdateAutoCheckGate.shared.tryMarkChecked() else { return }
        await check()
    }

    func check() async {
        guard !checking else { return }
        checking = true
        result = nil
        latestURL = nil
        defer { checking = false }
        guard let url = URL(string: "https://api.github.com/repos/Pedrol1908/BiliPai-iOS/releases/latest") else {
            result = "更新地址无效"
            return
        }
        var req = URLRequest(url: url)
        req.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        req.setValue("BiliPai-iOS", forHTTPHeaderField: "User-Agent")
        req.timeoutInterval = 15
        do {
            let (data, response) = try await URLSession.shared.data(for: req)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                result = "当前版本 \(currentVersion)（暂无发布版本信息）"
                return
            }
            guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let tag = json["tag_name"] as? String, !tag.isEmpty else {
                result = "当前版本 \(currentVersion)，无法解析更新信息"
                return
            }
            if let html = json["html_url"] as? String { latestURL = URL(string: html) }
            let latest = tag.trimmingCharacters(in: CharacterSet(charactersIn: "vV"))
            if latest == currentVersion {
                result = "已是最新版本 \(currentVersion)"
            } else {
                result = "发现新版本 \(latest)（当前 \(currentVersion)）"
            }
        } catch {
            result = "检查更新失败：\(error.localizedDescription)"
        }
    }
}
