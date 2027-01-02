import Foundation

/// 上游 video/VivoVideoCardTransition.kt 的 Swift 对照：vivo/iQOO OneShot 窗口协议适配（品牌判定、窗口坐标打开/返回、开始结束回调记录、协议反射失败回退）。
struct VivoVideoCardTransitionSpec: Equatable {
    var isVivoDevice: Bool
    var protocolAvailable: Bool
    var usesWindowCoordinates: Bool = true
    var recordsStartedCallback: Bool
    var recordsFinishedCallback: Bool
    var supportsBlur: Bool
    var fallsBackToDefaultTransition: Bool
}

func isVivoBrandName(_ value: String) -> Bool {
    let lower = value.lowercased()
    return lower == "vivo" || lower == "iqoo"
}

func resolveVivoVideoCardTransitionSpec(manufacturer: String, brand: String, protocolReflectionSucceeded: Bool, hasBlurMethod: Bool) -> VivoVideoCardTransitionSpec {
    let isVivo = isVivoBrandName(manufacturer) || isVivoBrandName(brand)
    let usable = isVivo && protocolReflectionSucceeded
    return VivoVideoCardTransitionSpec(isVivoDevice: isVivo, protocolAvailable: usable, recordsStartedCallback: usable, recordsFinishedCallback: usable, supportsBlur: usable && hasBlurMethod, fallsBackToDefaultTransition: !usable)
}

func shouldUseVivoCardTransition(manufacturer: String, brand: String, protocolReflectionSucceeded: Bool) -> Bool {
    (isVivoBrandName(manufacturer) || isVivoBrandName(brand)) && protocolReflectionSucceeded
}