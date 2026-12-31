import Foundation

/// 上游 dynamic/components/DynamicMajorCardPolicy.kt 的 Swift 对照：动态大卡（通用/音乐/课程/收藏夹/充电专属/屏蔽/不可用）模型与按钮文案解析。
struct DynamicMajorCardModel: Equatable {
    let title: String
    let subtitle: String
    let cover: String
    let jumpUrl: String
    let kindLabel: String
    var actionLabel: String = ""
    var enabled: Bool = true
}

struct DynamicCardButtonModel: Equatable {
    var status: Int = 0
    var checkText: String = ""
    var uncheckText: String = ""
    var jumpStyleText: String = ""
    var jumpUrl: String = ""
    var text: String = ""
}

struct DynamicCommonCardInput: Equatable {
    var title: String = ""
    var desc: String = ""
    var cover: String = ""
    var jumpUrl: String = ""
    var badgeText: String = ""
    var label: String = ""
}

struct DynamicMusicCardInput: Equatable {
    var title: String = ""
    var label: String = ""
    var cover: String = ""
    var jumpUrl: String = ""
}

struct DynamicCoursesCardInput: Equatable {
    var title: String = ""
    var subTitle: String = ""
    var desc: String = ""
    var cover: String = ""
    var jumpUrl: String = ""
    var badgeText: String = ""
}

struct DynamicMedialistCardInput: Equatable {
    var title: String = ""
    var subTitle: String = ""
    var cover: String = ""
    var jumpUrl: String = ""
    var badgeText: String = ""
}

struct DynamicUpowerCardInput: Equatable {
    var title: String = ""
    var titlePrefix: String = ""
    var lightIcon: String = ""
    var darkIcon: String = ""
    var lightBackground: String = ""
    var darkBackground: String = ""
    var jumpUrl: String = ""
    var button: DynamicCardButtonModel? = nil
}

struct DynamicBlockedCardInput: Equatable {
    var title: String = ""
    var hintMessage: String = ""
    var blockedType: Int = 0
    var lightIcon: String = ""
    var darkIcon: String = ""
    var lightBackground: String = ""
    var darkBackground: String = ""
    var button: DynamicCardButtonModel? = nil
}

struct DynamicMajorInput: Equatable {
    var type: String = ""
    var common: DynamicCommonCardInput? = nil
    var music: DynamicMusicCardInput? = nil
    var courses: DynamicCoursesCardInput? = nil
    var medialist: DynamicMedialistCardInput? = nil
    var upowerCommon: DynamicUpowerCardInput? = nil
    var blocked: DynamicBlockedCardInput? = nil
    var noneTips: String? = nil
    var hasArchive: Bool = false
}

private func dynamicBlank(_ value: String) -> Bool {
    value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

private func dynamicNonBlank(_ value: String, _ fallback: String) -> String {
    dynamicBlank(value) ? fallback : value
}

func resolveDynamicCardButtonLabel(_ button: DynamicCardButtonModel?) -> String {
    guard let button = button else { return "" }
    let primary = button.status == 2 ? button.checkText : button.uncheckText
    if !dynamicBlank(primary) { return primary }
    return button.jumpStyleText
}

func resolveDynamicMajorCard(_ major: DynamicMajorInput?, darkTheme: Bool, isOnlyFans: Bool = false, hasVisibleBodyContent: Bool = false) -> DynamicMajorCardModel? {
    if let major = major {
        if let common = major.common, !dynamicBlank(common.title) || !dynamicBlank(common.desc) {
            let title = dynamicBlank(common.title) ? common.desc : common.title
            let subtitle = common.desc == common.title ? "" : common.desc
            let kindLabel = dynamicNonBlank(common.badgeText, dynamicNonBlank(common.label, "相关内容"))
            return DynamicMajorCardModel(title: title, subtitle: subtitle, cover: common.cover, jumpUrl: common.jumpUrl, kindLabel: kindLabel)
        }
        if let music = major.music, !dynamicBlank(music.title) {
            return DynamicMajorCardModel(title: music.title, subtitle: music.label, cover: music.cover, jumpUrl: music.jumpUrl, kindLabel: "音乐")
        }
        if let courses = major.courses, !dynamicBlank(courses.title) {
            var parts: [String] = []
            for value in [courses.subTitle, courses.desc] where !dynamicBlank(value) && !parts.contains(value) { parts.append(value) }
            let kindLabel = dynamicNonBlank(courses.badgeText, "课程")
            return DynamicMajorCardModel(title: courses.title, subtitle: parts.joined(separator: " · "), cover: courses.cover, jumpUrl: courses.jumpUrl, kindLabel: kindLabel)
        }
        if let medialist = major.medialist, !dynamicBlank(medialist.title) {
            let subtitle = dynamicNonBlank(medialist.subTitle, "收藏夹")
            let kindLabel = dynamicNonBlank(medialist.badgeText, "收藏夹")
            return DynamicMajorCardModel(title: medialist.title, subtitle: subtitle, cover: medialist.cover, jumpUrl: medialist.jumpUrl, kindLabel: kindLabel)
        }
        if let upower = major.upowerCommon, !dynamicBlank(upower.title) {
            let icon = darkTheme ? upower.darkIcon : upower.lightIcon
            let background = darkTheme ? upower.darkBackground : upower.lightBackground
            let cover = dynamicNonBlank(icon, background)
            let jumpUrl = dynamicNonBlank(upower.jumpUrl, upower.button?.jumpUrl ?? "")
            return DynamicMajorCardModel(title: upower.title, subtitle: upower.titlePrefix, cover: cover, jumpUrl: jumpUrl, kindLabel: "充电专属", actionLabel: resolveDynamicCardButtonLabel(upower.button))
        }
        if major.blocked != nil || major.type == "MAJOR_TYPE_BLOCKED" {
            let blocked = major.blocked
            let rawTitle = (blocked?.title ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let hintMessage = (blocked?.hintMessage ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let blockedType = blocked?.blockedType ?? 0
            let isChargingBlocked = isOnlyFans || blockedType == 1 || blockedType == 3 || blockedType == 4 || rawTitle.contains("充电") || hintMessage.contains("充电")
            let defaultTitle = isChargingBlocked ? "充电专属动态" : "内容暂不可用"
            let defaultSubtitle = isChargingBlocked ? "该内容为充电专属动态，充电后可查看完整内容" : ""
            let resolvedTitle: String
            if !dynamicBlank(rawTitle) { resolvedTitle = rawTitle }
            else if !dynamicBlank(hintMessage) { resolvedTitle = hintMessage }
            else { resolvedTitle = defaultTitle }
            let resolvedSubtitle: String
            if !dynamicBlank(rawTitle) && !dynamicBlank(hintMessage) && hintMessage != rawTitle { resolvedSubtitle = hintMessage }
            else if dynamicBlank(rawTitle) && dynamicBlank(hintMessage) { resolvedSubtitle = defaultSubtitle }
            else if isChargingBlocked && !resolvedTitle.contains("充电") { resolvedSubtitle = defaultTitle }
            else { resolvedSubtitle = "" }
            let icon = darkTheme ? (blocked?.darkIcon ?? "") : (blocked?.lightIcon ?? "")
            let background = darkTheme ? (blocked?.darkBackground ?? "") : (blocked?.lightBackground ?? "")
            let jumpUrl = (blocked?.button?.jumpUrl ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let kindLabel = isChargingBlocked ? "充电专属" : "提示"
            let actionLabel = (blocked?.button?.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            return DynamicMajorCardModel(title: resolvedTitle, subtitle: resolvedSubtitle, cover: dynamicNonBlank(icon, background), jumpUrl: jumpUrl, kindLabel: kindLabel, actionLabel: actionLabel, enabled: !dynamicBlank(jumpUrl))
        }
        if let tips = major.noneTips, !dynamicBlank(tips) {
            return DynamicMajorCardModel(title: tips, subtitle: "内容暂不可用", cover: "", jumpUrl: "", kindLabel: "提示", enabled: false)
        }
    }
    if isOnlyFans && !hasVisibleBodyContent && major?.hasArchive != true {
        return DynamicMajorCardModel(title: "充电专属动态", subtitle: "该内容为充电专属动态，充电后可查看完整内容", cover: "", jumpUrl: "", kindLabel: "充电专属", enabled: false)
    }
    return nil
}