import Foundation

struct AccountProfile: Codable, Equatable {
    let mid: Int
    let name: String
    let avatar: String?
    let vipType: Int?
}

/// 登录态与偏好设置的本地持久化中心
final class CredentialVault: ObservableObject {
    @Published private(set) var cookies: [String: String] = [:]
    @Published var profile: AccountProfile?
    @Published var preferredQuality: Int = 80 { didSet { saveSettings() } }
    @Published var autoHighestQuality: Bool = false { didSet { saveSettings() } }
    @Published var danmakuEnabled: Bool = true { didSet { saveSettings() } }
    @Published var danmakuOpacity: Double = 0.9 { didSet { saveSettings() } }
    @Published var autoPlayNext: Bool = false { didSet { saveSettings() } }
    @Published var defaultRate: Double = 1.0 { didSet { saveSettings() } }
    @Published var rememberLastRate: Bool = false { didSet { saveSettings() } }
    @Published var longPressSpeed: Bool = true { didSet { saveSettings() } }
    @Published var autoPlayOnOpen: Bool = true { didSet { saveSettings() } }
    @Published var backgroundPlayback: Bool = true { didSet { saveSettings() } }
    @Published var audioFocusEnabled: Bool = true { didSet { saveSettings() } }
    @Published var sleepFadeEnabled: Bool = true { didSet { saveSettings() } }
    @Published var listenAutoResume: Bool = true { didSet { saveSettings() } }
    @Published var startupAutoPlay: Bool = true { didSet { saveSettings() } }
    @Published var sleepFadeDuration: Int = 12 { didSet { saveSettings() } }
    @Published var showResumeNotice: Bool = true { didSet { saveSettings() } }
    @Published var showDetailRelatedVideos: Bool = true { didSet { saveSettings() } }
    @Published var danmakuSpeed: Double = 1.0 { didSet { saveSettings() } }
    @Published var danmakuFontScale: Double = 1.0 { didSet { saveSettings() } }
    @Published var danmakuAllowScroll: Bool = true { didSet { saveSettings() } }
    @Published var danmakuAllowTop: Bool = true { didSet { saveSettings() } }
    @Published var danmakuAllowBottom: Bool = true { didSet { saveSettings() } }
    @Published var danmakuAllowColorful: Bool = true { didSet { saveSettings() } }
    @Published var danmakuAllowSpecial: Bool = true { didSet { saveSettings() } }
    @Published var danmakuMergeDuplicates: Bool = true { didSet { saveSettings() } }
    @Published var danmakuMergeWindow: Int = 15 { didSet { saveSettings() } }
    @Published var danmakuDisplayArea: Double = 0.5 { didSet { saveSettings() } }
    @Published var danmakuLineHeight: Double = 1.2 { didSet { saveSettings() } }
    @Published var danmakuStaticDuration: Double = 4.0 { didSet { saveSettings() } }
    @Published var danmakuStaticToScroll: Bool = false { didSet { saveSettings() } }
    @Published var danmakuMassiveMode: Bool = false { didSet { saveSettings() } }
    @Published var doubleTapSeekEnabled: Bool = true { didSet { saveSettings() } }
    @Published var verticalGestureEnabled: Bool = true { didSet { saveSettings() } }
    @Published var likeFeedbackBannerEnabled: Bool = false { didSet { saveSettings() } }

    var isLoggedIn: Bool { cookies["SESSDATA"] != nil }
    var cookieHeader: String { cookies.map { "\($0.key)=\($0.value)" }.joined(separator: "; ") }

    private let cookieKey = "bilipai.cookies.v1"
    private let settingsKey = "bilipai.settings.v1"
    private let profileKey = "bilipai.profile.v1"

    init() {
        cookies = UserDefaults.standard.dictionary(forKey: cookieKey) as? [String: String] ?? [:]
        preferredQuality = UserDefaults.standard.object(forKey: settingsKey + ".quality") as? Int ?? 80
        autoHighestQuality = UserDefaults.standard.object(forKey: settingsKey + ".autoQuality") as? Bool ?? false
        danmakuEnabled = UserDefaults.standard.object(forKey: settingsKey + ".danmaku") as? Bool ?? true
        danmakuOpacity = UserDefaults.standard.object(forKey: settingsKey + ".dmOpacity") as? Double ?? 0.9
        autoPlayNext = UserDefaults.standard.object(forKey: settingsKey + ".autoNext") as? Bool ?? false
        defaultRate = UserDefaults.standard.object(forKey: settingsKey + ".rate") as? Double ?? 1.0
        rememberLastRate = UserDefaults.standard.object(forKey: settingsKey + ".rememberRate") as? Bool ?? false
        longPressSpeed = UserDefaults.standard.object(forKey: settingsKey + ".longPressSpeed") as? Bool ?? true
        autoPlayOnOpen = UserDefaults.standard.object(forKey: settingsKey + ".autoPlay") as? Bool ?? true
        backgroundPlayback = UserDefaults.standard.object(forKey: settingsKey + ".bgPlay") as? Bool ?? true
        audioFocusEnabled = UserDefaults.standard.object(forKey: settingsKey + ".audioFocus") as? Bool ?? true
        sleepFadeEnabled = UserDefaults.standard.object(forKey: settingsKey + ".sleepFade") as? Bool ?? true
        listenAutoResume = UserDefaults.standard.object(forKey: settingsKey + ".listenResume") as? Bool ?? true
        startupAutoPlay = UserDefaults.standard.object(forKey: settingsKey + ".startupResume") as? Bool ?? true
        sleepFadeDuration = UserDefaults.standard.object(forKey: settingsKey + ".sleepFadeSec") as? Int ?? 12
        showResumeNotice = UserDefaults.standard.object(forKey: settingsKey + ".resumeNotice") as? Bool ?? true
        showDetailRelatedVideos = UserDefaults.standard.object(forKey: settingsKey + ".detailRelated") as? Bool ?? true
        danmakuSpeed = UserDefaults.standard.object(forKey: settingsKey + ".dmSpeed") as? Double ?? 1.0
        danmakuFontScale = UserDefaults.standard.object(forKey: settingsKey + ".dmFont") as? Double ?? 1.0
        danmakuAllowScroll = UserDefaults.standard.object(forKey: settingsKey + ".dmScroll") as? Bool ?? true
        danmakuAllowTop = UserDefaults.standard.object(forKey: settingsKey + ".dmTop") as? Bool ?? true
        danmakuAllowBottom = UserDefaults.standard.object(forKey: settingsKey + ".dmBottom") as? Bool ?? true
        danmakuAllowColorful = UserDefaults.standard.object(forKey: settingsKey + ".dmColor") as? Bool ?? true
        danmakuAllowSpecial = UserDefaults.standard.object(forKey: settingsKey + ".dmSpecial") as? Bool ?? true
        danmakuMergeDuplicates = UserDefaults.standard.object(forKey: settingsKey + ".dmMerge") as? Bool ?? true
        danmakuMergeWindow = UserDefaults.standard.object(forKey: settingsKey + ".dmMergeWin") as? Int ?? 15
        danmakuDisplayArea = UserDefaults.standard.object(forKey: settingsKey + ".dmArea") as? Double ?? 0.5
        danmakuLineHeight = UserDefaults.standard.object(forKey: settingsKey + ".dmLine") as? Double ?? 1.2
        danmakuStaticDuration = UserDefaults.standard.object(forKey: settingsKey + ".dmStatic") as? Double ?? 4.0
        danmakuStaticToScroll = UserDefaults.standard.object(forKey: settingsKey + ".dmStaticToScroll") as? Bool ?? false
        danmakuMassiveMode = UserDefaults.standard.object(forKey: settingsKey + ".dmMassive") as? Bool ?? false
        doubleTapSeekEnabled = UserDefaults.standard.object(forKey: settingsKey + ".doubleTapSeek") as? Bool ?? true
        verticalGestureEnabled = UserDefaults.standard.object(forKey: settingsKey + ".verticalGesture") as? Bool ?? true
        likeFeedbackBannerEnabled = UserDefaults.standard.object(forKey: settingsKey + ".likeFeedbackBanner") as? Bool ?? false
        if let data = UserDefaults.standard.data(forKey: profileKey),
           let p = try? JSONDecoder().decode(AccountProfile.self, from: data) { profile = p }
        _ = NotificationCenter.default.addObserver(forName: .settingsBackupRestored, object: nil, queue: .main) { [weak self] _ in
            self?.reloadPreferences()
        }
    }

    /// 从 UserDefaults 重新载入播放/弹幕偏好（设置备份恢复后刷新）
    func reloadPreferences() {
        let d = UserDefaults.standard
        let k = settingsKey
        preferredQuality = d.object(forKey: k + ".quality") as? Int ?? 80
        autoHighestQuality = d.object(forKey: k + ".autoQuality") as? Bool ?? false
        danmakuEnabled = d.object(forKey: k + ".danmaku") as? Bool ?? true
        danmakuOpacity = d.object(forKey: k + ".dmOpacity") as? Double ?? 0.9
        autoPlayNext = d.object(forKey: k + ".autoNext") as? Bool ?? false
        defaultRate = d.object(forKey: k + ".rate") as? Double ?? 1.0
        rememberLastRate = d.object(forKey: k + ".rememberRate") as? Bool ?? false
        longPressSpeed = d.object(forKey: k + ".longPressSpeed") as? Bool ?? true
        autoPlayOnOpen = d.object(forKey: k + ".autoPlay") as? Bool ?? true
        backgroundPlayback = d.object(forKey: k + ".bgPlay") as? Bool ?? true
        audioFocusEnabled = d.object(forKey: k + ".audioFocus") as? Bool ?? true
        sleepFadeEnabled = d.object(forKey: k + ".sleepFade") as? Bool ?? true
        listenAutoResume = d.object(forKey: k + ".listenResume") as? Bool ?? true
        startupAutoPlay = d.object(forKey: k + ".startupResume") as? Bool ?? true
        sleepFadeDuration = d.object(forKey: k + ".sleepFadeSec") as? Int ?? 12
        showResumeNotice = d.object(forKey: k + ".resumeNotice") as? Bool ?? true
        showDetailRelatedVideos = d.object(forKey: k + ".detailRelated") as? Bool ?? true
        danmakuSpeed = d.object(forKey: k + ".dmSpeed") as? Double ?? 1.0
        danmakuFontScale = d.object(forKey: k + ".dmFont") as? Double ?? 1.0
        danmakuAllowScroll = d.object(forKey: k + ".dmScroll") as? Bool ?? true
        danmakuAllowTop = d.object(forKey: k + ".dmTop") as? Bool ?? true
        danmakuAllowBottom = d.object(forKey: k + ".dmBottom") as? Bool ?? true
        danmakuAllowColorful = d.object(forKey: k + ".dmColor") as? Bool ?? true
        danmakuAllowSpecial = d.object(forKey: k + ".dmSpecial") as? Bool ?? true
        danmakuMergeDuplicates = d.object(forKey: k + ".dmMerge") as? Bool ?? true
        danmakuMergeWindow = d.object(forKey: k + ".dmMergeWin") as? Int ?? 15
        danmakuDisplayArea = d.object(forKey: k + ".dmArea") as? Double ?? 0.5
        danmakuLineHeight = d.object(forKey: k + ".dmLine") as? Double ?? 1.2
        danmakuStaticDuration = d.object(forKey: k + ".dmStatic") as? Double ?? 4.0
        danmakuStaticToScroll = d.object(forKey: k + ".dmStaticToScroll") as? Bool ?? false
        danmakuMassiveMode = d.object(forKey: k + ".dmMassive") as? Bool ?? false
        doubleTapSeekEnabled = d.object(forKey: k + ".doubleTapSeek") as? Bool ?? true
        verticalGestureEnabled = d.object(forKey: k + ".verticalGesture") as? Bool ?? true
        likeFeedbackBannerEnabled = d.object(forKey: k + ".likeFeedbackBanner") as? Bool ?? false
    }

    func setCookie(_ name: String, _ value: String) {
        guard !name.isEmpty, !value.isEmpty else { return }
        cookies[name] = value
        persistCookies()
    }

    /// 从扫码回调 URL 中提取 SESSDATA / bili_jct / DedeUserID 等
    func absorbCookies(from url: URL) {
        guard let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else { return }
        for item in items {
            if let value = item.value, !value.isEmpty {
                cookies[item.name] = value
            }
        }
        persistCookies()
    }

    /// 回收响应头 Set-Cookie
    func absorbSetCookie(from response: HTTPURLResponse) {
        guard let raw = response.value(forHTTPHeaderField: "Set-Cookie") else { return }
        for part in raw.split(separator: ",") where part.contains("=") {
            let pair = part.split(separator: ";", maxSplits: 1).first.map(String.init) ?? String(part)
            let kv = pair.split(separator: "=", maxSplits: 1)
            if kv.count == 2 {
                let k = kv[0].trimmingCharacters(in: .whitespaces)
                let v = kv[1].trimmingCharacters(in: .whitespaces)
                if !k.isEmpty && !v.isEmpty { cookies[k] = v }
            }
        }
        persistCookies()
    }

    func saveProfile(_ profile: AccountProfile?) {
        self.profile = profile
        if let profile, let data = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(data, forKey: profileKey)
        } else {
            UserDefaults.standard.removeObject(forKey: profileKey)
        }
    }

    /// 导入浏览器复制的 Cookie 头（如 "SESSDATA=xxx; bili_jct=yyy"）
    func absorbCookieHeader(_ raw: String) {
        if let parsed = LoginCookieImportPolicy.parseLoginCookieHeader(raw) {
            for (k, v) in parsed.values where !k.isEmpty && !v.isEmpty { cookies[k] = v }
        } else {
            for part in raw.split(separator: ";") {
                let kv = part.split(separator: "=", maxSplits: 1)
                if kv.count == 2 {
                    let k = kv[0].trimmingCharacters(in: .whitespacesAndNewlines)
                    let v = kv[1].trimmingCharacters(in: .whitespacesAndNewlines)
                    if !k.isEmpty && !v.isEmpty { cookies[k] = v }
                }
            }
        }
        persistCookies()
    }

    func signOut() {
        cookies.removeAll()
        saveProfile(nil)
        persistCookies()
    }

    private func persistCookies() {
        UserDefaults.standard.set(cookies, forKey: cookieKey)
    }

    private func saveSettings() {
        UserDefaults.standard.set(preferredQuality, forKey: settingsKey + ".quality")
        UserDefaults.standard.set(autoHighestQuality, forKey: settingsKey + ".autoQuality")
        UserDefaults.standard.set(danmakuEnabled, forKey: settingsKey + ".danmaku")
        UserDefaults.standard.set(danmakuOpacity, forKey: settingsKey + ".dmOpacity")
        UserDefaults.standard.set(autoPlayNext, forKey: settingsKey + ".autoNext")
        UserDefaults.standard.set(defaultRate, forKey: settingsKey + ".rate")
        UserDefaults.standard.set(rememberLastRate, forKey: settingsKey + ".rememberRate")
        UserDefaults.standard.set(longPressSpeed, forKey: settingsKey + ".longPressSpeed")
        UserDefaults.standard.set(autoPlayOnOpen, forKey: settingsKey + ".autoPlay")
        UserDefaults.standard.set(backgroundPlayback, forKey: settingsKey + ".bgPlay")
        UserDefaults.standard.set(audioFocusEnabled, forKey: settingsKey + ".audioFocus")
        UserDefaults.standard.set(sleepFadeEnabled, forKey: settingsKey + ".sleepFade")
        UserDefaults.standard.set(listenAutoResume, forKey: settingsKey + ".listenResume")
        UserDefaults.standard.set(startupAutoPlay, forKey: settingsKey + ".startupResume")
        UserDefaults.standard.set(sleepFadeDuration, forKey: settingsKey + ".sleepFadeSec")
        UserDefaults.standard.set(showResumeNotice, forKey: settingsKey + ".resumeNotice")
        UserDefaults.standard.set(showDetailRelatedVideos, forKey: settingsKey + ".detailRelated")
        UserDefaults.standard.set(danmakuSpeed, forKey: settingsKey + ".dmSpeed")
        UserDefaults.standard.set(danmakuFontScale, forKey: settingsKey + ".dmFont")
        UserDefaults.standard.set(danmakuAllowScroll, forKey: settingsKey + ".dmScroll")
        UserDefaults.standard.set(danmakuAllowTop, forKey: settingsKey + ".dmTop")
        UserDefaults.standard.set(danmakuAllowBottom, forKey: settingsKey + ".dmBottom")
        UserDefaults.standard.set(danmakuAllowColorful, forKey: settingsKey + ".dmColor")
        UserDefaults.standard.set(danmakuAllowSpecial, forKey: settingsKey + ".dmSpecial")
        UserDefaults.standard.set(danmakuMergeDuplicates, forKey: settingsKey + ".dmMerge")
        UserDefaults.standard.set(danmakuMergeWindow, forKey: settingsKey + ".dmMergeWin")
        UserDefaults.standard.set(danmakuDisplayArea, forKey: settingsKey + ".dmArea")
        UserDefaults.standard.set(danmakuLineHeight, forKey: settingsKey + ".dmLine")
        UserDefaults.standard.set(danmakuStaticDuration, forKey: settingsKey + ".dmStatic")
        UserDefaults.standard.set(danmakuStaticToScroll, forKey: settingsKey + ".dmStaticToScroll")
        UserDefaults.standard.set(danmakuMassiveMode, forKey: settingsKey + ".dmMassive")
        UserDefaults.standard.set(doubleTapSeekEnabled, forKey: settingsKey + ".doubleTapSeek")
        UserDefaults.standard.set(verticalGestureEnabled, forKey: settingsKey + ".verticalGesture")
        UserDefaults.standard.set(likeFeedbackBannerEnabled, forKey: settingsKey + ".likeFeedbackBanner")
    }
}