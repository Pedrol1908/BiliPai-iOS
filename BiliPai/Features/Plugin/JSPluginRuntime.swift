import Foundation
import JavaScriptCore

/// 适配上游 `.bilipai.js` / `.bpx.js` 扩展：用系统 JavaScriptCore（解释执行，无 JIT）运行用户导入的过滤脚本。
/// 脚本约定：定义 `function shouldHide(item) { ... }`，item 为 `{ title, desc, author, duration }`；返回 true 表示隐藏该视频。
final class JSPluginRuntime {
    static let shared = JSPluginRuntime()

    struct Plugin: Codable {
        let name: String
        let script: String
    }

    private var entries: [(plugin: Plugin, context: JSContext)] = []
    private let storeKey = "bilipai.jsplugins.v1"
    private var loaded = false

    private init() {
        _ = NotificationCenter.default.addObserver(forName: .settingsBackupRestored, object: nil, queue: .main) { [weak self] _ in
            self?.reload()
        }
    }

    /// 从 UserDefaults 重新载入 JS 过滤插件（设置备份恢复后刷新）
    func reload() {
        entries.removeAll()
        loaded = false
        ensureLoaded()
    }

    private func ensureLoaded() {
        guard !loaded else { return }
        loaded = true
        guard let data = UserDefaults.standard.data(forKey: storeKey),
              let saved = try? JSONDecoder().decode([Plugin].self, from: data) else { return }
        for plugin in saved { _ = attach(plugin) }
    }

    private func attach(_ plugin: Plugin) -> Bool {
        guard let context = JSContext() else { return false }
        context.exceptionHandler = { _, _ in }
        context.evaluateScript(plugin.script)
        guard context.exception == nil else { return false }
        guard context.evaluateScript("typeof shouldHide === 'function'")?.toBool() == true else { return false }
        entries.append((plugin, context))
        return true
    }

    @discardableResult
    func install(name: String, script: String) -> Bool {
        ensureLoaded()
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let plugin = Plugin(name: trimmedName.isEmpty ? "插件 \(entries.count + 1)" : trimmedName, script: script)
        entries.removeAll { $0.plugin.name == plugin.name }
        guard attach(plugin) else { return false }
        persist()
        return true
    }

    var pluginNames: [String] {
        ensureLoaded()
        return entries.map { $0.plugin.name }
    }

    func remove(_ name: String) {
        ensureLoaded()
        entries.removeAll { $0.plugin.name == name }
        persist()
    }

    /// 任一插件返回 true 即隐藏该条目
    func shouldHide(_ item: FeedItem) -> Bool {
        ensureLoaded()
        guard !entries.isEmpty else { return false }
        let payload: [String: Any] = [
            "title": item.title ?? "",
            "desc": item.desc ?? "",
            "author": item.owner?.name ?? "",
            "duration": item.duration?.value ?? 0,
        ]
        for entry in entries {
            guard let fn = entry.context.objectForKeyedSubscript("shouldHide") else { continue }
            guard let result = fn.call(withArguments: [payload]) else { continue }
            if result.toBool() { return true }
        }
        return false
    }

    /// 弹幕增强槽：脚本定义 `function filterDanmaku(text) { return true }` 返回 true 表示屏蔽该弹幕
    func shouldHideDanmaku(_ text: String) -> Bool {
        evaluateBoolHook("filterDanmaku", argument: text)
    }

    /// 评论净化槽：脚本定义 `function filterComment(text) { return true }` 返回 true 表示屏蔽该评论
    func shouldHideComment(_ text: String) -> Bool {
        evaluateBoolHook("filterComment", argument: text)
    }

    /// 直播弹幕槽：脚本定义 `function filterLiveDanmaku(text) { return true }` 返回 true 表示屏蔽该条直播弹幕
    func shouldHideLiveDanmaku(_ text: String) -> Bool {
        evaluateBoolHook("filterLiveDanmaku", argument: text)
    }

    private func evaluateBoolHook(_ hook: String, argument: String) -> Bool {
        ensureLoaded()
        guard !entries.isEmpty else { return false }
        for entry in entries {
            guard entry.context.evaluateScript("typeof \(hook) === 'function'")?.toBool() == true else { continue }
            guard let fn = entry.context.objectForKeyedSubscript(hook) else { continue }
            guard let result = fn.call(withArguments: [argument]) else { continue }
            if result.toBool() { return true }
        }
        return false
    }

    private func persist() {
        let list = entries.map { $0.plugin }
        if let data = try? JSONEncoder().encode(list) {
            UserDefaults.standard.set(data, forKey: storeKey)
        }
    }
}