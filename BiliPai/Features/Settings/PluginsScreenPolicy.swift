import Foundation

/// 上游 settings/screen/PluginsScreen.kt 的 Swift 对照：插件中心（皮肤资源 UA/大小上限 33554432/导入错误归一与 HTTP 码解析、JS 插件下载错误与 8KiB 分块读取上限报错、常用入口固定顺序与 BPX 工坊开关）。
let PLUGINS_SCREEN_USER_AGENT = "BiliPai"
let UI_SKIN_ARCHIVE_LIMIT_BYTES = 33_554_432
let UI_SKIN_ARCHIVE_LIMIT_RAW_MESSAGE = "装扮存档解压后内容超过 33554432 字节"
let UI_SKIN_ARCHIVE_LIMIT_RELAXED_MESSAGE = "装扮存档资源较大，已放宽导入限制；请重新选择该装扮包导入"
let UI_SKIN_IMPORT_FAILED_DEFAULT_MESSAGE = "皮肤包导入失败"
let PLUGIN_SOURCE_READ_CHUNK_BYTES = 8192
let SHOW_BPX_WORKSHOP = true
let PLUGIN_CENTER_COMMON_ORDER: [String] = ["SPONSOR_BLOCK", "FEED_FILTER", "TODAY_WATCH"]

struct UiSkinImportErrorSpec: Equatable {
    let kind: String
    let message: String
    let httpCode: Int?
}

func resolveUiSkinImportErrorMessageSpec(rawMessage: String?) -> UiSkinImportErrorSpec {
    let message = (rawMessage ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    if message.isEmpty {
        return UiSkinImportErrorSpec(kind: "default", message: UI_SKIN_IMPORT_FAILED_DEFAULT_MESSAGE, httpCode: nil)
    }
    if message.contains(UI_SKIN_ARCHIVE_LIMIT_RAW_MESSAGE) {
        return UiSkinImportErrorSpec(kind: "archiveLimit", message: UI_SKIN_ARCHIVE_LIMIT_RELAXED_MESSAGE, httpCode: nil)
    }
    if message.hasPrefix("皮肤资源下载失败: HTTP ") {
        let codeText = String(message.dropFirst("皮肤资源下载失败: HTTP ".count)).trimmingCharacters(in: .whitespacesAndNewlines)
        if let code = Int(codeText) {
            return UiSkinImportErrorSpec(kind: "httpError", message: "皮肤资源下载失败: HTTP \(code)", httpCode: code)
        }
    }
    return UiSkinImportErrorSpec(kind: "raw", message: message, httpCode: nil)
}

func resolveUiSkinRemoteDownloadErrorSpec(httpCode: Int) -> String {
    "皮肤资源下载失败: HTTP \(httpCode)"
}

func resolveJsPluginDownloadErrorSpec(httpCode: Int) -> String {
    "JS plugin download failed: HTTP \(httpCode)"
}

func pluginSourceLimitExceededMessageSpec(limitBytes: Int) -> String {
    "插件文件超过 \(limitBytes / 1024) KiB"
}