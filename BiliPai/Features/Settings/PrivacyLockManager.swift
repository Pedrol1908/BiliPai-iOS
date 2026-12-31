import SwiftUI
import LocalAuthentication

/// 隐私内容锁定（适配上游 PrivacyAuthenticationPolicy / PrivacyAuthenticationPrompt：生物识别或锁屏密码验证）
@MainActor
final class PrivacyLockManager: ObservableObject {
    static let shared = PrivacyLockManager()
    private static let key = "bilipai.privacy.lock"

    @Published var enabled: Bool {
        didSet {
            UserDefaults.standard.set(enabled, forKey: Self.key)
            unlocked = !enabled
            if !enabled { errorMessage = nil }
        }
    }
    @Published private(set) var unlocked: Bool
    @Published var errorMessage: String? = nil

    private init() {
        let initial = UserDefaults.standard.bool(forKey: Self.key)
        enabled = initial
        unlocked = !initial
        _ = NotificationCenter.default.addObserver(forName: .settingsBackupRestored, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.reload() }
        }
    }

    func reload() {
        let saved = UserDefaults.standard.bool(forKey: Self.key)
        if saved != enabled { enabled = saved }
        else if saved { unlocked = false }
    }

    func lock() {
        if enabled { unlocked = false }
    }

    /// 使用 Face ID / Touch ID / 设备密码验证，成功后解锁当前会话
    func authenticate(reason: String = "解锁 BiliPai 隐私内容") async {
        let context = LAContext()
        var authError: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &authError) else {
            errorMessage = "请先在系统设置中启用面容 ID / 触控 ID 或锁屏密码"
            unlocked = false
            return
        }
        let success: Bool = await withCheckedContinuation { continuation in
            context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason) { ok, _ in
                continuation.resume(returning: ok)
            }
        }
        if success {
            unlocked = true
            errorMessage = nil
        } else {
            unlocked = false
            errorMessage = "解锁未完成，请重试"
        }
    }
}

struct PrivacyLockView: View {
    @ObservedObject private var manager = PrivacyLockManager.shared
    @State private var authenticating = false

    var body: some View {
        ZStack {
            Rectangle().fill(.ultraThinMaterial).ignoresSafeArea()
            VStack(spacing: 14) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 42))
                    .foregroundStyle(BiliPalette.rose)
                Text("隐私内容已锁定").font(.headline)
                Text("使用面容 ID / 触控 ID 或锁屏密码继续")
                    .font(.caption).foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                if let error = manager.errorMessage {
                    Text(error).font(.caption).foregroundStyle(.red).multilineTextAlignment(.center)
                }
                Button {
                    Task {
                        authenticating = true
                        await manager.authenticate()
                        authenticating = false
                    }
                } label: {
                    HStack(spacing: 8) {
                        if authenticating { ProgressView().scaleEffect(0.8) }
                        Text("解锁")
                    }
                    .padding(.horizontal, 26).padding(.vertical, 10)
                }
                .buttonStyle(.borderedProminent)
                .tint(BiliPalette.rose)
                .disabled(authenticating)
            }
            .padding(28)
        }
        .task {
            if !manager.unlocked {
                authenticating = true
                await manager.authenticate()
                authenticating = false
            }
        }
    }
}
