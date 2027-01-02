import SwiftUI
import Foundation

struct WebDavConfig {
    let baseUrl: String
    let username: String
    let password: String
    let remoteDir: String
}

final class WebDavBackupStore: ObservableObject {
    static let shared = WebDavBackupStore()
    @Published var baseUrl: String { didSet { UserDefaults.standard.set(baseUrl, forKey: "bilipai.webdav.baseUrl") } }
    @Published var username: String { didSet { UserDefaults.standard.set(username, forKey: "bilipai.webdav.username") } }
    @Published var password: String { didSet { UserDefaults.standard.set(password, forKey: "bilipai.webdav.password") } }
    @Published var remoteDir: String { didSet { UserDefaults.standard.set(remoteDir, forKey: "bilipai.webdav.remoteDir") } }
    @Published var enabled: Bool { didSet { UserDefaults.standard.set(enabled, forKey: "bilipai.webdav.enabled") } }

    private init() {
        let u = UserDefaults.standard
        baseUrl = u.string(forKey: "bilipai.webdav.baseUrl") ?? ""
        username = u.string(forKey: "bilipai.webdav.username") ?? ""
        password = u.string(forKey: "bilipai.webdav.password") ?? ""
        remoteDir = u.string(forKey: "bilipai.webdav.remoteDir") ?? WEBDAV_DEFAULT_REMOTE_DIR_SPEC.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        enabled = u.object(forKey: "bilipai.webdav.enabled") as? Bool ?? false
    }

    var config: WebDavConfig {
        WebDavConfig(baseUrl: baseUrl, username: username, password: password, remoteDir: remoteDir)
    }
}

enum WebDavBackupError: LocalizedError {
    case invalidConfiguration
    case http(Int)

    var errorDescription: String? {
        switch self {
        case .invalidConfiguration: return "请填写有效的 WebDAV 服务器地址"
        case .http(let code): return "WebDAV 请求失败（HTTP \(code)）"
        }
    }
}

/// WebDAV 备份客户端（对齐上游 WebDavBackupService 的 iOS 等效实现：MKCOL 建目录 + PUT 上传 + GET 下载）
enum WebDavBackupManager {
    static let remoteFileName = "BiliPai-backup.json"

    private static func directoryURL(config: WebDavConfig) -> URL? {
        var base = config.baseUrl.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !base.isEmpty else { return nil }
        if !base.contains("://") { base = "https://" + base }
        guard var comps = URLComponents(string: base) else { return nil }
        var path = comps.path
        if !path.hasSuffix("/") { path += "/" }
        let dir = config.remoteDir.trimmingCharacters(in: CharacterSet(charactersIn: "/ "))
        if !dir.isEmpty { path += dir + "/" }
        comps.path = path
        return comps.url
    }

    static func targetURL(config: WebDavConfig) -> URL? {
        directoryURL(config: config)?.appendingPathComponent(remoteFileName)
    }

    private static func authorize(_ request: inout URLRequest, config: WebDavConfig) {
        let token = Data("\(config.username):\(config.password)".utf8).base64EncodedString()
        request.setValue("Basic \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("BiliPai-iOS", forHTTPHeaderField: "User-Agent")
    }

    /// 测试 WebDAV 服务器连通性与认证（OPTIONS 目录请求）
    static func testConnection(config: WebDavConfig) async throws -> Int {
        guard let dirURL = directoryURL(config: config) else { throw WebDavBackupError.invalidConfiguration }
        var req = URLRequest(url: dirURL)
        req.httpMethod = "OPTIONS"
        req.timeoutInterval = TimeInterval(WEBDAV_CONNECT_TIMEOUT_SEC)
        authorize(&req, config: config)
        let (_, response) = try await URLSession.shared.data(for: req)
        guard let http = response as? HTTPURLResponse else { throw WebDavBackupError.http(-1) }
        guard (200..<300).contains(http.statusCode) else { throw WebDavBackupError.http(http.statusCode) }
        return http.statusCode
    }

    static func upload(data: Data, config: WebDavConfig) async throws {
        guard let dirURL = directoryURL(config: config), let fileURL = targetURL(config: config) else {
            throw WebDavBackupError.invalidConfiguration
        }
        // 尝试创建远程目录（已存在会返回 405/301 等，忽略即可）
        var mkcol = URLRequest(url: dirURL)
        mkcol.httpMethod = "MKCOL"
        mkcol.timeoutInterval = TimeInterval(WEBDAV_WRITE_TIMEOUT_SEC)
        authorize(&mkcol, config: config)
        _ = try? await URLSession.shared.data(for: mkcol)

        var req = URLRequest(url: fileURL)
        req.httpMethod = "PUT"
        req.timeoutInterval = TimeInterval(WEBDAV_WRITE_TIMEOUT_SEC)
        authorize(&req, config: config)
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = data
        let (_, response) = try await URLSession.shared.data(for: req)
        guard let http = response as? HTTPURLResponse else { throw WebDavBackupError.http(-1) }
        guard (200..<300).contains(http.statusCode) else { throw WebDavBackupError.http(http.statusCode) }
    }

    static func download(config: WebDavConfig) async throws -> Data {
        guard let fileURL = targetURL(config: config) else { throw WebDavBackupError.invalidConfiguration }
        var req = URLRequest(url: fileURL)
        req.httpMethod = "GET"
        req.timeoutInterval = TimeInterval(WEBDAV_READ_TIMEOUT_SEC)
        authorize(&req, config: config)
        let (data, response) = try await URLSession.shared.data(for: req)
        guard let http = response as? HTTPURLResponse else { throw WebDavBackupError.http(-1) }
        guard (200..<300).contains(http.statusCode) else { throw WebDavBackupError.http(http.statusCode) }
        return data
    }
}

struct WebDavBackupView: View {
    @ObservedObject private var store = WebDavBackupStore.shared
    @State private var working = false
    @State private var testing = false
    @State private var status: String?

    var body: some View {
        Form {
            Section("WebDAV 服务器") {
                TextField("服务器地址（如 https://dav.example.com/dav/）", text: $store.baseUrl)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                TextField("用户名", text: $store.username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                SecureField("密码", text: $store.password)
                TextField("远程目录", text: $store.remoteDir)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                Toggle("导出设置时自动上传备份", isOn: $store.enabled)
            }
            Section("连接测试") {
                Button {
                    Task { await testConnection() }
                } label: {
                    HStack(spacing: 8) {
                        if testing { ProgressView().scaleEffect(0.7) }
                        Label(testing ? "测试中…" : "测试 WebDAV 连接", systemImage: "antenna.radiowaves.left.and.right")
                    }
                }
                .disabled(testing || !shouldEnableWebDavScreenReadySpec(isComplete: !store.baseUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty))
            }
            Section("备份操作") {
                if let status {
                    Text(status).font(.caption).foregroundStyle(.secondary)
                }
                Button {
                    Task { await uploadBackup() }
                } label: {
                    Label("上传当前设置备份", systemImage: "icloud.and.arrow.up")
                }
                .disabled(!shouldEnableWebDavBackupNowSpec(ready: shouldEnableWebDavScreenReadySpec(isComplete: !store.baseUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty), isBusy: working))
                Button {
                    Task { await downloadAndRestore() }
                } label: {
                    Label("下载并恢复设置备份", systemImage: "icloud.and.arrow.down")
                }
                .disabled(!shouldEnableWebDavBackupNowSpec(ready: shouldEnableWebDavScreenReadySpec(isComplete: !store.baseUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty), isBusy: working))
                if working { ProgressView().tint(BiliPalette.rose) }
                if let status {
                    Text(status).font(.caption).foregroundStyle(.secondary)
                }
            }
            Section("说明") {
                Text("远程文件名为 \(WebDavBackupManager.remoteFileName)，保存在远程目录中。恢复将覆盖本地外观、播放、弹幕与过滤规则等设置，不包含登录 Cookie 与账号资料。")
                    .font(.caption2).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("WebDAV 备份")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func testConnection() async {
        testing = true
        status = "正在测试 WebDAV 连接…"
        do {
            let code = try await WebDavBackupManager.testConnection(config: store.config)
            status = "连接成功（HTTP \(code)）"
        } catch {
            status = "连接失败：\(error.localizedDescription)"
        }
        testing = false
    }

    private func uploadBackup() async {
        working = true
        status = nil
        defer { working = false }
        do {
            let data = try SettingsBackupManager.exportData()
            try await WebDavBackupManager.upload(data: data, config: store.config)
            status = "已上传设置备份"
        } catch {
            status = error.localizedDescription
        }
    }

    private func downloadAndRestore() async {
        working = true
        status = nil
        defer { working = false }
        do {
            let data = try await WebDavBackupManager.download(config: store.config)
            let count = try SettingsBackupManager.restore(data)
            status = "已从 WebDAV 恢复 \(count) 项设置"
        } catch {
            status = error.localizedDescription
        }
    }
}
