import Foundation

/// 重复回复检测（对齐上游 RepeatedReplyDetector：同一评论区相似长评论被多位作者在 15 分钟内重复发送）
enum RepeatedReplyDetector {
    private static let minTextLength = 24
    private static let minAuthors = 3
    private static let windowSeconds = 15 * 60
    private static let maxNearVariants = 24

    private struct TextKey: Hashable {
        let normalized: String
        init(_ normalized: String) { self.normalized = normalized }
        var start: String { String(normalized.prefix(12)) }
        var end: String { String(normalized.suffix(12)) }
        var grams: Set<String> {
            let chars = Array(normalized)
            guard chars.count >= 3 else { return [] }
            var set = Set<String>()
            for index in 0...(chars.count - 3) { set.insert(String(chars[index..<(index + 3)])) }
            return set
        }
        func isNear(_ other: TextKey) -> Bool {
            let a = normalized.count
            let b = other.normalized.count
            guard a > 0, b > 0 else { return false }
            if min(a, b) * 100 < max(a, b) * 82 { return false }
            let ga = grams
            let gb = other.grams
            let common = ga.intersection(gb).count
            let union = ga.count + gb.count - common
            return union > 0 && common * 100 >= union * 82
        }
    }

    private struct Sample {
        let rpid: Int
        let mid: Int
        let ctime: Int
        let text: TextKey
    }

    private static func normalize(_ raw: String) -> String {
        let folded = raw.precomposedStringWithCompatibilityMapping.lowercased()
        return String(folded.filter { $0.isLetter || $0.isNumber })
    }

    private static func makeText(_ raw: String) -> TextKey? {
        let normalized = normalize(raw)
        guard normalized.count >= minTextLength else { return nil }
        guard Set(normalized).count >= 10 else { return nil }
        return TextKey(normalized)
    }

    /// 返回判定为重复刷屏的 rpid 集合
    static func detect(_ replies: [CommentReply], exemptAuthors: Set<Int> = []) -> Set<Int> {
        var seen = Set<Int>()
        var samples: [Sample] = []

        func visit(_ reply: CommentReply) {
            if let rpid = reply.rpid?.value, rpid > 0,
               let mid = reply.mid?.value, mid > 0,
               let ctime = reply.ctime?.value, ctime > 0,
               !exemptAuthors.contains(mid), seen.insert(rpid).inserted {
                if let text = makeText(reply.content?.message ?? "") {
                    samples.append(Sample(rpid: rpid, mid: mid, ctime: ctime, text: text))
                }
            }
            for child in reply.replies ?? [] { visit(child) }
        }
        for reply in replies { visit(reply) }
        guard !samples.isEmpty else { return [] }

        var byText: [TextKey: [Sample]] = [:]
        for sample in samples { byText[sample.text, default: []].append(sample) }
        var heads: [String: [TextKey]] = [:]
        var tails: [String: [TextKey]] = [:]
        for key in byText.keys {
            heads[key.start, default: []].append(key)
            tails[key.end, default: []].append(key)
        }

        var repeated = Set<Int>()
        for (text, exact) in byText {
            var variantKeys = Set<TextKey>()
            for key in (heads[text.start] ?? []).prefix(maxNearVariants) where key != text { variantKeys.insert(key) }
            for key in (tails[text.end] ?? []).prefix(maxNearVariants) where key != text { variantKeys.insert(key) }
            var matches = exact
            for variant in variantKeys where text.isNear(variant) {
                matches.append(contentsOf: byText[variant] ?? [])
            }
            guard matches.count >= minAuthors else { continue }
            markWindows(subject: text, samples: matches.sorted { $0.ctime < $1.ctime }, repeated: &repeated)
        }
        return repeated
    }

    private static func markWindows(subject: TextKey, samples: [Sample], repeated: inout Set<Int>) {
        var authors: [Int: Int] = [:]
        var end = 0
        var markedEnd = 0
        for start in 0..<samples.count {
            let base = samples[start].ctime
            while end < samples.count, samples[end].ctime - base <= windowSeconds {
                authors[samples[end].mid, default: 0] += 1
                end += 1
            }
            if authors.count >= minAuthors, markedEnd < end {
                let from = max(start, markedEnd)
                for index in from..<end {
                    let match = samples[index]
                    if match.text == subject { repeated.insert(match.rpid) }
                }
                markedEnd = end
            }
            let mid = samples[start].mid
            if let count = authors[mid], count > 1 { authors[mid] = count - 1 } else { authors.removeValue(forKey: mid) }
        }
    }
}
