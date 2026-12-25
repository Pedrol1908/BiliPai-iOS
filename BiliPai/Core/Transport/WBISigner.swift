import Foundation
import CryptoKit

/// B 站 Web 接口 wbi 签名（img_key + sub_key → mixin_key → w_rid）
final class WBISigner {
    private let permutation = [
        46, 47, 18, 2, 53, 8, 23, 32, 15, 50, 10, 31, 58, 3, 45, 35,
        27, 43, 5, 49, 33, 9, 42, 19, 29, 28, 14, 39, 12, 38, 41, 13,
        37, 48, 7, 16, 24, 55, 40, 61, 26, 17, 0, 1, 60, 51, 30, 4,
        22, 25, 54, 21, 56, 59, 6, 63, 57, 62, 11, 36, 20, 34, 44, 52
    ]

    private var imgKey = ""
    private var subKey = ""
    private var mixinKey = ""
    private let lock = NSLock()

    func update(imgURL: String?, subURL: String?) {
        let img = WBISigner.filenameKey(imgURL)
        let sub = WBISigner.filenameKey(subURL)
        guard !img.isEmpty, !sub.isEmpty else { return }
        let raw = img + sub
        guard raw.count >= 32 else { return }
        let mixed = String(permutation.compactMap { idx in
            raw.count > idx ? raw[raw.index(raw.startIndex, offsetBy: idx)] : nil
        })
        lock.lock()
        imgKey = img
        subKey = sub
        mixinKey = String(mixed.prefix(32))
        lock.unlock()
    }

    var isReady: Bool {
        lock.lock(); defer { lock.unlock() }
        return !mixinKey.isEmpty
    }

    /// 给参数追加 wts 与 w_rid，并保证 query 编码顺序与签名串一致
    func signed(_ params: [(String, String)]) -> [(String, String)] {
        lock.lock()
        let key = mixinKey
        lock.unlock()
        var all = params.filter { $0.0 != "wts" && $0.0 != "w_rid" }
        all.append(("wts", String(Int(Date().timeIntervalSince1970))))
        let cleaned = all.map { ($0.0, WBISigner.sanitize($0.1)) }.sorted { $0.0 < $1.0 }
        let query = cleaned.map { "\($0.0)=\(WBISigner.encoded($0.1))" }.joined(separator: "&")
        let rid = WBISigner.md5(query + key)
        return cleaned + [("w_rid", rid)]
    }

    static func filenameKey(_ urlString: String?) -> String {
        guard let s = urlString, let url = URL(string: s) else { return "" }
        return url.deletingPathExtension().lastPathComponent
    }

    static func sanitize(_ value: String) -> String {
        value.filter { !"!'()*".contains($0) }
    }

    static func encoded(_ value: String) -> String {
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-._~"))
        return value.addingPercentEncoding(withAllowedCharacters: allowed) ?? value
    }

    static func md5(_ text: String) -> String {
        Insecure.MD5.hash(data: Data(text.utf8)).map { String(format: "%02x", $0) }.joined()
    }
}