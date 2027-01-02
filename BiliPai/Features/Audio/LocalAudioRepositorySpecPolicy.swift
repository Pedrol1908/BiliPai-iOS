import Foundation

/// 上游 audio/local/LocalAudioRepository.kt 的 Swift 对照：本地音频仓库（删除结果四态、MEDIA_STORE 在 API30+ 走系统删除确认而 API29 以内先直接 delete 失败再按 RecoverableSecurityException 走确认、SAF 只读授权转 NeedsSafWritePermission、内存索引 trackId->model 与去重、清理顺序 删行/缓存/隐藏/混合歌单/队列/自动镜像、URI 可读性判定与清空音频库全流程）。
enum LocalAudioFileDeleteResultSpec: Equatable {
    case deleted
    case needsSystemConfirmation(intentSenderId: String)
    case needsSafWritePermission
    case failed(reason: String)
}

let LOCAL_AUDIO_ERR_INVALID_URI = "本地文件地址无效"
let LOCAL_AUDIO_ERR_DELETE_REQUEST_FAILED = "无法拉起系统删除确认，请改用“从本地库移除”"
let LOCAL_AUDIO_ERR_NOT_FOUND_OR_DENIED = "未找到对应本地文件或无删除权限"
let LOCAL_AUDIO_ERR_NO_DELETE_PERMISSION = "没有删除本地文件的权限"
let LOCAL_AUDIO_ERR_NO_DELETE_PERMISSION_HINT = "没有删除本地文件的权限，请改用“从本地库移除”"
let LOCAL_AUDIO_ERR_DELETE_FAILED = "删除本地文件失败"
let LOCAL_AUDIO_ERR_PROVIDER_UNSUPPORTED = "文件提供方不支持删除该文件"

enum LocalAudioSourceTypeSpec: String {
    case mediaStore = "MEDIA_STORE"
    case safFolder = "SAF_FOLDER"
}

func resolveLocalAudioDeleteRequestOutcomeSpec(sdkInt: Int, createRequestThrew: Bool) -> LocalAudioFileDeleteResultSpec {
    if createRequestThrew { return .failed(reason: LOCAL_AUDIO_ERR_DELETE_REQUEST_FAILED) }
    if sdkInt >= 30 { return .needsSystemConfirmation(intentSenderId: "system-delete-request") }
    return .deleted
}

func resolveLocalAudioDeleteExceptionSpec(sdkInt: Int, kind: String) -> LocalAudioFileDeleteResultSpec {
    switch kind {
    case "recoverableSecurity":
        return sdkInt >= 29 ? .needsSystemConfirmation(intentSenderId: "recoverable-action") : .failed(reason: LOCAL_AUDIO_ERR_NO_DELETE_PERMISSION)
    case "security":
        return .failed(reason: LOCAL_AUDIO_ERR_NO_DELETE_PERMISSION_HINT)
    default:
        return .failed(reason: LOCAL_AUDIO_ERR_DELETE_FAILED)
    }
}

func resolveSafDeleteOutcomeSpec(deleted: Bool, securityThrown: Bool, providerError: Bool) -> LocalAudioFileDeleteResultSpec {
    if securityThrown { return .needsSafWritePermission }
    if providerError { return .failed(reason: LOCAL_AUDIO_ERR_DELETE_FAILED) }
    return deleted ? .deleted : .failed(reason: LOCAL_AUDIO_ERR_PROVIDER_UNSUPPORTED)
}

func isLocalAudioUriReadableSpec(uriString: String, makesFileWithPath: Bool, fileExists: Bool, fileReadable: Bool, descriptorOpened: Bool) -> Bool {
    if uriString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return false }
    let isFileScheme = uriString.lowercased().hasPrefix("file:")
    if isFileScheme {
        return makesFileWithPath && fileExists && fileReadable
    }
    return descriptorOpened
}

func shouldHideLocalAudioTrackSpec(trackId: String, hiddenTrackIds: [String]) -> Bool {
    hiddenTrackIds.contains(trackId)
}

func shouldTriggerSystemDeleteFlowSpec(sdkInt: Int) -> Bool {
    sdkInt >= 30
}

struct LocalAudioRemovePlanSpec: Equatable {
    let deleteRow: Bool = true
    let evictCache: Bool = true
    let rememberHidden: Bool
    let cleanupMixedPlaylists: Bool
    let removeFromQueueAndPauseIfPlaying: Bool
    let removeQueuedOnly: Bool
    let syncAutoMirrorAfter: Bool = true
}

func resolveLocalAudioRemovePlanSpec(rememberHidden: Bool, cleanupMixedPlaylists: Bool) -> LocalAudioRemovePlanSpec {
    LocalAudioRemovePlanSpec(
        rememberHidden: rememberHidden,
        cleanupMixedPlaylists: cleanupMixedPlaylists,
        removeFromQueueAndPauseIfPlaying: !rememberHidden,
        removeQueuedOnly: rememberHidden
    )
}

func resolveLocalAudioAutoMirrorActionSpec(trackCount: Int) -> String {
    trackCount == 0 ? "clear" : "publish"
}