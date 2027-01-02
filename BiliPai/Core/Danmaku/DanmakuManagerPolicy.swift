import Foundation

/// 上游 video/danmaku/DanmakuManager.kt 的 Swift 对照：弹幕管理器策略（点击用户哈希归一为去空白串；自己是本人判定要求 currentMid>0 且哈希可转为同一 mid；加载结果应用门控要求期望 cid>0 且与当前 cid 相等、期望代际与当前代际相等；每个播放身份独立会话，横竖屏只重绑视图不共享播放器/数据/请求代际；存在作用域包装、按 playbackIdentity 记忆、按 sessionKey 隔离记忆；本地发送弹幕按 key 归并进窗口，插入时保持排序；渲染层类型解析）。
let DANMAKU_MANAGER_SPEC_LOCAL_SENT_PREFIX = "local:"

struct DanmakuManagerSpecLoadGate: Equatable {
    let expectedCid: Int64
    let expectedGeneration: Int64
    let currentCid: Int64
    let currentGeneration: Int64
}

func resolveDanmakuManagerSpecClickUserHash(_ rawUserHash: String) -> String {
    rawUserHash.trimmingCharacters(in: .whitespacesAndNewlines)
}

func resolveDanmakuManagerSpecClickIsSelf(userHash: String, currentMid: Int64) -> Bool {
    guard currentMid > 0 else { return false }
    return Int64(userHash) == currentMid
}

func shouldApplyDanmakuManagerSpecLoadResult(expectedCid: Int64, expectedGeneration: Int64, currentCid: Int64, currentGeneration: Int64) -> Bool {
    expectedCid > 0 && expectedCid == currentCid && expectedGeneration == currentGeneration
}

func shouldApplyDanmakuManagerSpecLoadResult(gate: DanmakuManagerSpecLoadGate) -> Bool {
    shouldApplyDanmakuManagerSpecLoadResult(expectedCid: gate.expectedCid, expectedGeneration: gate.expectedGeneration, currentCid: gate.currentCid, currentGeneration: gate.currentGeneration)
}

func resolveDanmakuManagerSpecSessionKey(playbackIdentity: String, generation: Int64) -> String {
    playbackIdentity + "#" + String(generation)
}

func shouldIsolateDanmakuManagerSpecSession(previousKey: AnyHashable?, nextKey: AnyHashable?) -> Bool {
    previousKey != nextKey
}

func resolveDanmakuManagerSpecLocalSentKey(bvid: String, progressMs: Int64, content: String) -> String {
    DANMAKU_MANAGER_SPEC_LOCAL_SENT_PREFIX + bvid + "@" + String(progressMs) + ":" + content
}

func shouldMergeDanmakuManagerSpecLocalSent(isLocal: Bool, alreadyPresent: Bool) -> Bool {
    isLocal && !alreadyPresent
}

func resolveDanmakuManagerSpecRenderLayerType(isLive: Bool, hasScroll: Bool, hasTop: Bool, hasBottom: Bool) -> String {
    if isLive { return "LIVE" }
    if hasScroll { return "SCROLL" }
    if hasTop { return "TOP" }
    if hasBottom { return "BOTTOM" }
    return "NONE"
}

func resolveDanmakuManagerSpecLoadTimeoutMs() -> Int64 { 8_000 }