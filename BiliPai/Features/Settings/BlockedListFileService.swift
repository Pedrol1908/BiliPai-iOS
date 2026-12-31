import Foundation

/// 上游 BlockedListFileService.kt 的 Swift 对照：黑名单 JSON 文件导出/导入与文件名生成。
final class BlockedListFileService {
    func exportJSON(to url: URL, json: String) -> Result<Void, Error> {
        Result {
            let data = Data(json.utf8)
            try data.write(to: url, options: .atomic)
        }
    }

    func readImportText(from url: URL) -> Result<String, Error> {
        Result {
            let data = try Data(contentsOf: url)
            guard let text = String(data: data, encoding: .utf8) else {
                throw NSError(domain: "bilipai.blockedList", code: -1, userInfo: [NSLocalizedDescriptionKey: "无法读取黑名单 JSON 文件"])
            }
            return text
        }
    }
}

enum BlockedListFileNaming {
    static func buildBlockedListJsonFileName(epochMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000)) -> String {
        "bilipai-blocked-ups-\(epochMs).json"
    }
}