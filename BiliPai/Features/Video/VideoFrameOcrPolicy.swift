import Foundation

/// 上游 video/ocr/VideoFrameOcrPolicy.kt 的 Swift 对照：画面文字识别（块 id 递增、CRLF 归一/逐行 trim/去空行/换行拼接、按选中 id 用双换行连接、三类失败文案（模型下载中/GMS 不可用/默认重试））。
struct VideoFrameOcrBlockSpec: Equatable {
    let id: Int
    let text: String
}

enum VideoFrameOcrResultSpec: Equatable {
    case success([VideoFrameOcrBlockSpec])
    case failure(String)
}

func normalizeOcrBlocksSpec(_ rawBlocks: [String]) -> [VideoFrameOcrBlockSpec] {
    var nextId = 0
    var out: [VideoFrameOcrBlockSpec] = []
    for raw in rawBlocks {
        let cleaned = raw
            .replacingOccurrences(of: "\r\n", with: "\n")
            .components(separatedBy: "\n")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: "\n")
        if cleaned.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { continue }
        out.append(VideoFrameOcrBlockSpec(id: nextId, text: cleaned))
        nextId += 1
    }
    return out
}

func joinSelectedOcrTextSpec(blocks: [VideoFrameOcrBlockSpec], selectedIds: Set<Int>) -> String {
    blocks.filter { selectedIds.contains($0.id) }.map { $0.text }.joined(separator: "\n\n")
}

func resolveOcrFailureMessageSpec(rawError: String?) -> String {
    let lowered = (rawError ?? "").lowercased()
    if lowered.contains("waiting for") || lowered.contains("download") || lowered.contains("module") {
        return "正在首次准备端侧识字模型，请保持联网稍后重试"
    }
    if lowered.contains("gms") || lowered.contains("play services") || lowered.contains("unavailable") {
        return "当前设备缺少 Google Play 服务，暂不支持端侧文字识别"
    }
    return "未能识别当前画面文字，请换一帧重试"
}