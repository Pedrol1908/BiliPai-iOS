import Foundation

/// 上游 PlayerErrorRecoveryPolicy.kt（含 core-player 实现）的 Swift 对照：播放错误恢复动作决策、网络/解码/超时错误识别。
enum PlayerErrorRecoveryAction: Equatable {
    case fallbackPremiumAudio, switchCdn, retryNetwork, retryDecoderFallback, retryPlayerTimeout, retryNonNetwork, giveUp
}

private let ERROR_CODE_TIMEOUT = 1003
private let ERROR_CODE_IO_UNSPECIFIED = 2000
private let ERROR_CODE_IO_NETWORK_CONNECTION_FAILED = 2001
private let ERROR_CODE_IO_NETWORK_CONNECTION_TIMEOUT = 2002
private let ERROR_CODE_IO_BAD_HTTP_STATUS = 2004
private let ERROR_CODE_IO_FILE_NOT_FOUND = 2005
private let ERROR_CODE_DECODER_INIT_FAILED = 4001
private let ERROR_CODE_DECODER_QUERY_FAILED = 4002
private let ERROR_CODE_DECODING_FAILED = 4003
private let ERROR_CODE_DECODING_FORMAT_EXCEEDS_CAPABILITIES = 4004
private let ERROR_CODE_DECODING_FORMAT_UNSUPPORTED = 4005
private let ERROR_CODE_DECODING_RESOURCES_RECLAIMED = 4006

func decidePlayerErrorRecovery(errorCode: Int, hasCdnAlternatives: Bool, retryCount: Int, maxRetries: Int, cdnSwitchCount: Int, maxCdnSwitches: Int, isDecoderLikeFailure: Bool, isPremiumAudioFailure: Bool = false, isPlayerTimeoutFailure: Bool = false) -> PlayerErrorRecoveryAction {
    if isPremiumAudioFailure { return .fallbackPremiumAudio }
    if isPlayerTimeoutFailure || errorCode == ERROR_CODE_TIMEOUT {
        return retryCount < 1 ? .retryPlayerTimeout : .giveUp
    }
    if isNetworkPlaybackError(errorCode: errorCode) {
        if hasCdnAlternatives && cdnSwitchCount < maxCdnSwitches { return .switchCdn }
        if retryCount < maxRetries { return .retryNetwork }
        return .giveUp
    }
    if isDecoderLikeFailure && retryCount < 2 { return .retryDecoderFallback }
    if retryCount < 1 { return .retryNonNetwork }
    return .giveUp
}

func isNetworkPlaybackError(errorCode: Int) -> Bool {
    [ERROR_CODE_IO_NETWORK_CONNECTION_FAILED, ERROR_CODE_IO_NETWORK_CONNECTION_TIMEOUT, ERROR_CODE_IO_UNSPECIFIED, ERROR_CODE_IO_BAD_HTTP_STATUS, ERROR_CODE_IO_FILE_NOT_FOUND].contains(errorCode)
}

func isDecoderErrorCode(_ errorCode: Int) -> Bool {
    [ERROR_CODE_DECODER_INIT_FAILED, ERROR_CODE_DECODER_QUERY_FAILED, ERROR_CODE_DECODING_FAILED, ERROR_CODE_DECODING_FORMAT_EXCEEDS_CAPABILITIES, ERROR_CODE_DECODING_FORMAT_UNSUPPORTED, ERROR_CODE_DECODING_RESOURCES_RECLAIMED].contains(errorCode)
}

func isDecoderLikeFailure(errorMessage: String?, causeClassName: String?, errorCode: Int = 0) -> Bool {
    if isDecoderErrorCode(errorCode) { return true }
    let message = (errorMessage ?? "").lowercased()
    let cause = (causeClassName ?? "").lowercased()
    return message.contains("decoder") || message.contains("mediacodec") || message.contains("renderer") || cause.contains("decoder") || cause.contains("mediacodec") || cause.contains("renderer")
}

func isPlayerTimeoutFailure(errorMessage: String?, causeClassName: String?, causeMessage: String? = nil, errorCode: Int = 0) -> Bool {
    if errorCode == ERROR_CODE_TIMEOUT { return true }
    let message = (errorMessage ?? "").lowercased()
    let causeClass = (causeClassName ?? "").lowercased()
    let cause = (causeMessage ?? "").lowercased()
    return causeClass.contains("exotimeoutexception") || message.contains("detaching surface timed out") || cause.contains("detaching surface timed out") || message.contains("setting foreground mode timed out") || cause.contains("setting foreground mode timed out") || message.contains("player release timed out") || cause.contains("player release timed out")
}