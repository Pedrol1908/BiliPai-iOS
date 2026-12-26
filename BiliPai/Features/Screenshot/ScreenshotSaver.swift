import SwiftUI
import Photos
import UIKit

/// 视频截图：用 ImageRenderer 渲染带标题/时间戳/水印的卡片并保存到相册（适配上游 AppScreenshotCapture / AppScreenshotWatermark）
@MainActor
enum ScreenshotSaver {
    static func saveCard(title: String, time: TimeInterval, watermark: String = "BiliPai") async -> Bool {
        let card = ScreenshotCard(title: title, timeText: format(time), watermark: watermark)
            .frame(width: 1080, height: 608)
            .background(BiliPalette.brandGradient)
        let renderer = ImageRenderer(content: card)
        renderer.scale = 1
        guard let image = renderer.uiImage else { return false }
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else { return false }
        do {
            try await PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            }
            return true
        } catch {
            return false
        }
    }

    private static func format(_ t: TimeInterval) -> String {
        let total = Int(max(0, t.isFinite ? t : 0))
        return String(format: "%02d:%02d", total / 60, total % 60)
    }
}

private struct ScreenshotCard: View {
    let title: String
    let timeText: String
    let watermark: String
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Color.black.opacity(0.35)
            VStack(alignment: .leading, spacing: 18) {
                Spacer()
                Text(title).font(.system(size: 54, weight: .bold)).foregroundStyle(.white).lineLimit(2)
                HStack(spacing: 12) {
                    Image(systemName: "play.circle.fill").font(.system(size: 36)).foregroundStyle(.white)
                    Text(timeText).font(.system(size: 34, weight: .semibold).monospacedDigit()).foregroundStyle(.white)
                    Spacer()
                    Text("\(watermark) · 截图").font(.system(size: 26, weight: .medium)).foregroundStyle(.white.opacity(0.85))
                }
            }
            .padding(48)
        }
    }
}