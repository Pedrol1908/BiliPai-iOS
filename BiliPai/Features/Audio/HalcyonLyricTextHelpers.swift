import Foundation

/// 上游 HalcyonLyricTextHelpers.kt 的 Swift 对照：注音需求、RTL 文本与 CJK 字符判断。
enum HalcyonLyricTextHelpers {
    private static func isHan(_ v: UInt32) -> Bool { (0x4E00...0x9FFF).contains(v) || (0x3400...0x4DBF).contains(v) || (0x20000...0x2A6DF).contains(v) || (0xF900...0xFAFF).contains(v) }
    private static func isHiragana(_ v: UInt32) -> Bool { (0x3040...0x309F).contains(v) }
    private static func isKatakana(_ v: UInt32) -> Bool { (0x30A0...0x30FF).contains(v) }
    private static func isHangul(_ v: UInt32) -> Bool { (0xAC00...0xD7AF).contains(v) || (0x1100...0x11FF).contains(v) || (0x3130...0x318F).contains(v) }
    private static func isLatin(_ scalar: Unicode.Scalar) -> Bool {
        let v = scalar.value
        return (0x41...0x5A).contains(v) || (0x61...0x7A).contains(v) || (0xC0...0x24F).contains(v)
    }

    static func needsPhoneticAnnotation(_ text: String) -> Bool {
        for scalar in text.unicodeScalars where scalar.properties.isAlphabetic {
            if !isLatin(scalar) { return true }
        }
        return false
    }

    static func isRTLText(_ text: String) -> Bool {
        var rtl = 0; var ltr = 0
        for scalar in text.unicodeScalars {
            let v = scalar.value
            let isRTL = (0x590...0x5FF).contains(v) || (0x600...0x6FF).contains(v) || (0x750...0x77F).contains(v) || (0x8A0...0x8FF).contains(v) || (0xFB1D...0xFDFF).contains(v) || (0xFE70...0xFEFF).contains(v)
            if isRTL { rtl += 1 }
            else if scalar.properties.isAlphabetic { ltr += 1 }
        }
        return rtl > ltr
    }

    static func isCJKChar(_ scalar: Unicode.Scalar) -> Bool {
        let v = scalar.value
        return isHan(v) || isHiragana(v) || isKatakana(v) || isHangul(v)
    }

    static func isCJKIdeograph(_ scalar: Unicode.Scalar) -> Bool { isHan(scalar.value) }
    static func hasCJK(_ text: String) -> Bool { text.unicodeScalars.contains { isCJKChar($0) } }
    static func isKanjiOrHangul(_ scalar: Unicode.Scalar) -> Bool { isHan(scalar.value) || isHangul(scalar.value) }
}