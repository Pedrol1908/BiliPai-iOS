import SwiftUI
import AVFoundation
import Photos
import UserNotifications
import UIKit

struct AppPermissionItem: Identifiable {
    let id: String
    let title: String
    let detail: String
    let icon: String
    let status: String
    let granted: Bool?
}

@MainActor
final class PermissionSettingsModel: ObservableObject {
    @Published private(set) var items: [AppPermissionItem] = []
    @Published private(set) var loading = false

    func refresh() async {
        loading = true
        let notificationStatus: UNAuthorizationStatus = await withCheckedContinuation { continuation in
            UNUserNotificationCenter.current().getNotificationSettings { settings in
                continuation.resume(returning: settings.authorizationStatus)
            }
        }
        let photoStatus = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        let cameraStatus = AVCaptureDevice.authorizationStatus(for: .video)
        let micStatus = AVCaptureDevice.authorizationStatus(for: .audio)
        items = [
            AppPermissionItem(id: "notifications", title: "通知", detail: "用于直播开播提醒、消息通知与后台任务提示", icon: "bell.badge", status: statusText(notificationStatus), granted: granted(notificationStatus)),
            AppPermissionItem(id: "photos", title: "相册", detail: "用于保存视频截图、台词明信片与分享图片", icon: "photo.on.rectangle", status: photoText(photoStatus), granted: photoGranted(photoStatus)),
            AppPermissionItem(id: "camera", title: "相机", detail: "用于扫码登录与拍摄头像/投稿素材", icon: "camera", status: captureText(cameraStatus), granted: cameraStatus == .authorized),
            AppPermissionItem(id: "microphone", title: "麦克风", detail: "用于录制语音或视频投稿", icon: "mic", status: captureText(micStatus), granted: micStatus == .authorized),
            AppPermissionItem(id: "localNetwork", title: "本地网络", detail: "用于 AirPlay / DLNA 投屏与局域网设备发现，由系统设置管理", icon: "wifi", status: "系统管理", granted: nil)
        ]
        loading = false
    }

    private func granted(_ status: UNAuthorizationStatus) -> Bool {
        status == .authorized || status == .provisional || status == .ephemeral
    }

    private func statusText(_ status: UNAuthorizationStatus) -> String {
        switch status {
        case .authorized: return "已授权"
        case .provisional: return "临时授权"
        case .ephemeral: return "临时授权"
        case .denied: return "已拒绝"
        case .notDetermined: return "未请求"
        @unknown default: return "未知"
        }
    }

    private func photoGranted(_ status: PHAuthorizationStatus) -> Bool {
        status == .authorized || status == .limited
    }

    private func photoText(_ status: PHAuthorizationStatus) -> String {
        switch status {
        case .authorized: return "已授权"
        case .limited: return "受限访问"
        case .denied: return "已拒绝"
        case .restricted: return "受限制"
        case .notDetermined: return "未请求"
        @unknown default: return "未知"
        }
    }

    private func captureText(_ status: AVAuthorizationStatus) -> String {
        switch status {
        case .authorized: return "已授权"
        case .denied: return "已拒绝"
        case .restricted: return "受限制"
        case .notDetermined: return "未请求"
        @unknown default: return "未知"
        }
    }
}

/// 权限管理页（对齐上游 PermissionSettingsScreen 的 iOS 等效实现：展示系统权限用途与当前状态，跳转系统设置）
struct PermissionSettingsView: View {
    @StateObject private var model = PermissionSettingsModel()

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 12) {
                Text("BiliPai 仅在你使用对应功能时申请权限，可随时前往系统设置修改。")
                    .font(.caption).foregroundStyle(.secondary)
                if model.loading && model.items.isEmpty {
                    ProgressView().tint(BiliPalette.rose).padding(.top, 40).frame(maxWidth: .infinity)
                } else {
                    ForEach(model.items) { item in
                        permissionRow(item)
                    }
                }
                Button {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    Label("前往系统设置", systemImage: "gear")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(BiliPalette.rose)
                .padding(.top, 4)
            }
            .padding(14)
        }
        .navigationTitle("权限管理")
        .navigationBarTitleDisplayMode(.inline)
        .task { await model.refresh() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
            Task { await model.refresh() }
        }
    }

    private func permissionRow(_ item: AppPermissionItem) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: item.icon).font(.title3).foregroundStyle(BiliPalette.rose).frame(width: 30)
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(item.title).font(.subheadline.weight(.semibold))
                    Spacer()
                    Text(item.status)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(statusColor(item.granted))
                }
                Text(item.detail).font(.caption2).foregroundStyle(.secondary)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 14)
    }

    private func statusColor(_ granted: Bool?) -> Color {
        guard let granted else { return .secondary }
        return granted ? .green : .orange
    }
}
