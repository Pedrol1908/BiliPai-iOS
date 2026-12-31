import Foundation

/// 上游 message/notification/MessageNotificationProcess.kt 的 Swift 对照：应用私有进程后缀与轻量服务进程判定。
let MESSAGE_PROCESS_SUFFIX = ":message"
let WEB_PROCESS_SUFFIX = ":web"
let PUBLIC_WEB_PROCESS_SUFFIX = ":web_public"
let PLUGIN_PROCESS_SUFFIX = ":plugins"
let PLAYBACK_PROCESS_SUFFIX = ":playback"

func isPrivateAppProcess(processName: String?, packageName: String, suffix: String) -> Bool {
    guard let processName else { return false }
    return processName == packageName + suffix
}

func isMessageNotificationProcess(processName: String?, packageName: String) -> Bool {
    isPrivateAppProcess(processName: processName, packageName: packageName, suffix: MESSAGE_PROCESS_SUFFIX)
}

func isPluginProcess(processName: String?, packageName: String) -> Bool {
    isPrivateAppProcess(processName: processName, packageName: packageName, suffix: PLUGIN_PROCESS_SUFFIX)
}

func isWebProcess(processName: String?, packageName: String) -> Bool {
    isPrivateAppProcess(processName: processName, packageName: packageName, suffix: WEB_PROCESS_SUFFIX)
}

func isPublicWebProcess(processName: String?, packageName: String) -> Bool {
    isPrivateAppProcess(processName: processName, packageName: packageName, suffix: PUBLIC_WEB_PROCESS_SUFFIX)
}

func isLightweightServiceProcess(processName: String?, packageName: String) -> Bool {
    isMessageNotificationProcess(processName: processName, packageName: packageName) ||
        isPrivateAppProcess(processName: processName, packageName: packageName, suffix: PLAYBACK_PROCESS_SUFFIX) ||
        isPluginProcess(processName: processName, packageName: packageName) ||
        isWebProcess(processName: processName, packageName: packageName) ||
        isPublicWebProcess(processName: processName, packageName: packageName)
}