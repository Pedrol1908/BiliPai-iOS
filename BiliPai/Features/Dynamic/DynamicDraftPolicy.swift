import Foundation

/// 上游 dynamic/components/DynamicDraftStore.kt 的 Swift 对照：动态草稿图片约束（15MB 上限、MIME→扩展名、草稿键账号隔离）与保存/清理决策。
let DYNAMIC_DRAFT_MAX_IMAGE_BYTES: Int64 = 15 * 1024 * 1024

enum DynamicDraftImageValidation: Equatable {
    case ok, empty, tooLarge
}

enum DynamicDraftPolicy {
    static func draftKey(uid: Int64, key: String = "main") -> String? {
        uid > 0 ? "\(uid):\(key)" : nil
    }

    static func canLoad(uid: Int64) -> Bool { uid > 0 }

    static func extensionForMime(_ mime: String?) -> String {
        switch (mime ?? "").lowercased() {
        case "image/png": return "png"
        case "image/webp": return "webp"
        case "image/gif": return "gif"
        case "image/heic": return "heic"
        case "image/heif": return "heif"
        default: return "jpg"
        }
    }

    static func extensionForPath(_ path: String?) -> String {
        guard let path = path else { return "jpg" }
        let ext = path.split(separator: ".").last.map(String.init)?.lowercased() ?? ""
        switch ext {
        case "png": return "png"
        case "webp": return "webp"
        case "gif": return "gif"
        case "heic": return "heic"
        case "heif": return "heif"
        default: return "jpg"
        }
    }

    static func isRemoteUrl(_ value: String) -> Bool {
        let lower = value.lowercased()
        return lower.hasPrefix("https://") || lower.hasPrefix("http://")
    }

    static func isFileUrl(_ value: String) -> Bool {
        value.lowercased().hasPrefix("file://")
    }

    static func isDraftOwnedFile(value: String, folderPath: String) -> Bool {
        guard isFileUrl(value) else { return false }
        let normalizedFolder = folderPath.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let path = value.replacingOccurrences(of: "file://", with: "").trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        return path.hasPrefix(normalizedFolder + "/")
    }

    static func validateImageByteCount(_ total: Int64) -> DynamicDraftImageValidation {
        if total > DYNAMIC_DRAFT_MAX_IMAGE_BYTES { return .tooLarge }
        if total <= 0 { return .empty }
        return .ok
    }

    /// 新草稿提交成功后清理旧图片：只删除旧草稿中不再被保留的本地文件。
    static func filesToDelete(previous: [String], kept: [String]) -> [String] {
        let keptSet = Set(kept)
        var seen = Set<String>()
        return previous.filter { value in
            isFileUrl(value) && !keptSet.contains(value) && seen.insert(value).inserted
        }
    }
}