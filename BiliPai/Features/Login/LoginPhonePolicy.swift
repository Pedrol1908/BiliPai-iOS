import Foundation

/// 上游 LoginPhonePolicy.kt 的 Swift 对照：短信登录国际地区与验证码弹窗布局。
struct PhoneRegion: Equatable, Identifiable {
    let cid: Int
    let countryId: String
    let dialingCode: String
    let name: String
    let minDigits: Int
    let maxDigits: Int
    let isCommon: Bool

    var id: Int { cid }
    init(cid: Int, countryId: String, dialingCode: String, name: String, minDigits: Int, maxDigits: Int, isCommon: Bool = false) {
        self.cid = cid; self.countryId = countryId; self.dialingCode = dialingCode; self.name = name
        self.minDigits = minDigits; self.maxDigits = maxDigits; self.isCommon = isCommon
    }
}

struct CaptchaDialogLayoutPolicy: Equatable {
    let widthPx: Int
    let heightPx: Int
    let dimAmount: Float
}

struct PassportCountryItem: Equatable {
    let id: Int
    let countryId: String
    let cname: String
}

enum LoginPhonePolicy {
    static let defaultPhoneRegionCID = 1

    static func resolvePhoneDigitRange(countryId: String) -> ClosedRange<Int> {
        switch countryId {
        case "86": return 11...11
        case "852", "853", "65": return 8...8
        case "886": return 9...10
        case "1": return 10...10
        case "81": return 10...11
        case "82": return 9...11
        case "44": return 10...11
        case "61": return 9...9
        case "60": return 9...11
        case "33", "49", "39", "7": return 9...12
        default: return 6...15
        }
    }

    private static func phoneRegion(cid: Int, countryId: String, name: String, isCommon: Bool) -> PhoneRegion {
        let range = resolvePhoneDigitRange(countryId: countryId)
        return PhoneRegion(cid: cid, countryId: countryId, dialingCode: "+\(countryId)", name: name, minDigits: range.lowerBound, maxDigits: range.upperBound, isCommon: isCommon)
    }

    static func resolveFallbackPhoneRegions() -> [PhoneRegion] {
        [
            phoneRegion(cid: 1, countryId: "86", name: "中国大陆", isCommon: true),
            phoneRegion(cid: 5, countryId: "852", name: "中国香港特别行政区", isCommon: true),
            phoneRegion(cid: 2, countryId: "853", name: "中国澳门特别行政区", isCommon: true),
            phoneRegion(cid: 3, countryId: "886", name: "中国台湾", isCommon: true),
            phoneRegion(cid: 4, countryId: "1", name: "美国", isCommon: true),
            phoneRegion(cid: 9, countryId: "1", name: "加拿大", isCommon: true),
            phoneRegion(cid: 10, countryId: "81", name: "日本", isCommon: true),
            phoneRegion(cid: 12, countryId: "82", name: "韩国", isCommon: true),
            phoneRegion(cid: 11, countryId: "65", name: "新加坡", isCommon: true),
            phoneRegion(cid: 13, countryId: "60", name: "马来西亚", isCommon: true),
            phoneRegion(cid: 7, countryId: "61", name: "澳大利亚", isCommon: true),
            phoneRegion(cid: 14, countryId: "44", name: "英国", isCommon: true),
            phoneRegion(cid: 8, countryId: "33", name: "法国", isCommon: true),
            phoneRegion(cid: 16, countryId: "49", name: "德国", isCommon: true)
        ]
    }

    private static func toPhoneRegion(_ item: PassportCountryItem, isCommon: Bool) -> PhoneRegion? {
        guard item.id > 0 else { return nil }
        let countryId = item.countryId.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "+"))
        guard !countryId.isEmpty, countryId.allSatisfy({ $0.isNumber }) else { return nil }
        let name = item.cname.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return nil }
        return phoneRegion(cid: item.id, countryId: countryId, name: name, isCommon: isCommon)
    }

    static func mapPassportCountryListToPhoneRegions(common: [PassportCountryItem], others: [PassportCountryItem]) -> [PhoneRegion] {
        let mappedCommon = common.compactMap { toPhoneRegion($0, isCommon: true) }
        let mappedOthers = others.compactMap { toPhoneRegion($0, isCommon: false) }.sorted { $0.name < $1.name }
        var seen = Set(mappedCommon.map { $0.cid })
        let uniqueOthers = mappedOthers.filter { seen.insert($0.cid).inserted }
        return mappedCommon + uniqueOthers
    }

    static func filterPhoneRegions(_ regions: [PhoneRegion], query: String) -> [PhoneRegion] {
        let normalized = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if normalized.isEmpty { return regions }
        let digitsOnly = normalized.filter { $0.isNumber }
        let digitQuery = digitsOnly.isEmpty ? normalized : digitsOnly
        return regions.filter { region in
            region.name.lowercased().contains(normalized)
                || region.dialingCode.lowercased().contains(normalized)
                || region.countryId.contains(digitQuery)
                || String(region.cid) == digitsOnly
        }
    }

    static func resolveDefaultPhoneRegion(_ regions: [PhoneRegion]) -> PhoneRegion? {
        regions.first(where: { $0.cid == defaultPhoneRegionCID })
            ?? regions.first(where: { $0.countryId == "86" })
            ?? regions.first
    }

    static func isPhoneDigitsValidForRegion(phoneDigits: String, region: PhoneRegion) -> Bool {
        if phoneDigits.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return false }
        guard phoneDigits.allSatisfy({ $0.isNumber }) else { return false }
        return phoneDigits.count >= region.minDigits && phoneDigits.count <= region.maxDigits
    }

    static func isPhoneEligibleForCaptcha(phoneDigits: String, region: PhoneRegion) -> Bool {
        isPhoneDigitsValidForRegion(phoneDigits: phoneDigits, region: region)
    }

    static func resolveSmsApiCid(region: PhoneRegion) -> Int {
        Int(region.countryId) ?? region.cid
    }

    static func resolveCaptchaDialogLayoutPolicy(screenWidthPx: Int, screenHeightPx: Int, density: Float) -> CaptchaDialogLayoutPolicy {
        let widthPx = max(Int((Float(screenWidthPx) * 0.96).rounded()), 1)
        let heightPx = max(Int((Float(screenHeightPx) * 0.88).rounded()), 1)
        return CaptchaDialogLayoutPolicy(widthPx: widthPx, heightPx: heightPx, dimAmount: 0.42)
    }
}
