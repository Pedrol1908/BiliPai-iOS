import SwiftUI
import UIKit

/// 首页壁纸背景（适配上游 HomeWallpaperBackdrop / WallpaperEffectSliderControls）
@MainActor
final class HomeWallpaperStore: ObservableObject {
    static let shared = HomeWallpaperStore()
    @Published var enabled: Bool { didSet { UserDefaults.standard.set(enabled, forKey: "bilipai.wallpaper.enabled") } }
    @Published var blurRadius: Double { didSet { UserDefaults.standard.set(min(max(blurRadius, 0), 20), forKey: "bilipai.wallpaper.blur") } }
    @Published var dimAmount: Double { didSet { UserDefaults.standard.set(min(max(dimAmount, 0), 0.75), forKey: "bilipai.wallpaper.dim") } }
    @Published private(set) var image: UIImage? = nil
    private let fileURL: URL

    private init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        fileURL = docs.appendingPathComponent("BiliPaiWallpaper.jpg")
        let u = UserDefaults.standard
        enabled = u.bool(forKey: "bilipai.wallpaper.enabled")
        blurRadius = min(max(u.object(forKey: "bilipai.wallpaper.blur") as? Double ?? 8, 0), 20)
        dimAmount = min(max(u.object(forKey: "bilipai.wallpaper.dim") as? Double ?? 0.35, 0), 0.75)
        if let data = try? Data(contentsOf: fileURL) { image = UIImage(data: data) }
        _ = NotificationCenter.default.addObserver(forName: .settingsBackupRestored, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.reload() }
        }
    }

    func reload() {
        let u = UserDefaults.standard
        enabled = u.bool(forKey: "bilipai.wallpaper.enabled")
        blurRadius = min(max(u.object(forKey: "bilipai.wallpaper.blur") as? Double ?? 8, 0), 20)
        dimAmount = min(max(u.object(forKey: "bilipai.wallpaper.dim") as? Double ?? 0.35, 0), 0.75)
        if let data = try? Data(contentsOf: fileURL) { image = UIImage(data: data) }
    }

    var hasImage: Bool { image != nil }

    func setImage(_ newImage: UIImage) {
        guard let data = newImage.jpegData(compressionQuality: 0.85) else { return }
        try? data.write(to: fileURL, options: .atomic)
        image = newImage
    }

    func removeImage() {
        try? FileManager.default.removeItem(at: fileURL)
        image = nil
        enabled = false
    }
}
