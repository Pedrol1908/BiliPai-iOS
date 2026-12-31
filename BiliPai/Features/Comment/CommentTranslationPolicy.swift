import Foundation

/// 上游 CommentTranslationPolicy.kt 的 Swift 对照：根据评论正文语言构成判断是否显示翻译入口。
enum CommentTranslationPolicy {
    private static let urlRegex = try! NSRegularExpression(pattern: "(?i)\\b(?:https?://|www\\.)\\S+")
    private static let mentionRegex = try! NSRegularExpression(pattern: "@[^\\s@:：]+")
    private static let emoteRegex = try! NSRegularExpression(pattern: "\\[[^\\]\\n]{1,30}]" )
    private static let replyPrefixRegex = try! NSRegularExpression(pattern: "^\\s*回复\\s*(?:@[^\\s@:：]+|[^\\s:：]+)\\s*[:：]")

    private static func replacing(_ regex: NSRegularExpression, in text: String, with replacement: String) -> String {
        let range = NSRange(location: 0, length: (text as NSString).length)
        return regex.stringByReplacingMatches(in: text, range: range, withTemplate: replacement)
    }

    private static func isHan(_ scalar: Unicode.Scalar) -> Bool {
        let v = scalar.value
        return (0x4E00...0x9FFF).contains(v) || (0x3400...0x4DBF).contains(v) || (0x20000...0x2A6DF).contains(v)
    }

    private static func isLatin(_ scalar: Unicode.Scalar) -> Bool {
        let v = scalar.value
        return (0x41...0x5A).contains(v) || (0x61...0x7A).contains(v) || (0xC0...0x24F).contains(v)
    }

    static func shouldOfferCommentTranslation(switchValue: Int?, message: String, oid: Int64, rpid: Int64) -> Bool {
        if switchValue == 2 { return true }
        if oid <= 0 || rpid <= 0 { return false }
        var text = replacing(replyPrefixRegex, in: message, with: " ")
        text = replacing(urlRegex, in: text, with: " ")
        text = replacing(mentionRegex, in: text, with: " ")
        text = replacing(emoteRegex, in: text, with: " ")
        var foreignLetters = 0; var foreignWords = 0; var hanLetters = 0; var nonLatinLetters = 0; var inForeignWord = false
        for scalar in text.unicodeScalars {
            guard scalar.properties.isAlphabetic else { inForeignWord = false; continue }
            if isHan(scalar) { hanLetters += 1; inForeignWord = false }
            else if isLatin(scalar) {
                foreignLetters += 1
                if !inForeignWord { foreignWords += 1 }
                inForeignWord = true
            } else {
                nonLatinLetters += 1
                if !inForeignWord { foreignWords += 1 }
                inForeignWord = true
            }
        }
        return nonLatinLetters > 0 || (foreignLetters >= 3 && (hanLetters == 0 || (foreignWords >= 2 && foreignLetters >= hanLetters)))
    }
}