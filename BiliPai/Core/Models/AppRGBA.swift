import Foundation

/// 通用 RGBA 颜色值（0...1），供纯策略层做亮度、对比度与混合计算。
struct AppRGBA: Equatable {
    var red: Double
    var green: Double
    var blue: Double
    var alpha: Double

    init(red: Double, green: Double, blue: Double, alpha: Double = 1) {
        self.red = red
        self.green = green
        self.blue = blue
        self.alpha = alpha
    }

    init(hex: UInt32, alpha: Double = 1) {
        self.red = Double((hex >> 16) & 0xFF) / 255
        self.green = Double((hex >> 8) & 0xFF) / 255
        self.blue = Double(hex & 0xFF) / 255
        self.alpha = alpha
    }

    func withAlpha(_ value: Double) -> AppRGBA {
        AppRGBA(red: red, green: green, blue: blue, alpha: value)
    }

    static func lerp(_ start: AppRGBA, _ stop: AppRGBA, fraction: Double) -> AppRGBA {
        let t = min(max(fraction, 0), 1)
        return AppRGBA(
            red: start.red + (stop.red - start.red) * t,
            green: start.green + (stop.green - start.green) * t,
            blue: start.blue + (stop.blue - start.blue) * t,
            alpha: start.alpha + (stop.alpha - start.alpha) * t
        )
    }

    var luminance: Double {
        func channel(_ value: Double) -> Double {
            let v = min(max(value, 0), 1)
            return v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * channel(red) + 0.7152 * channel(green) + 0.0722 * channel(blue)
    }

    func contrastRatio(with other: AppRGBA) -> Double {
        let a = luminance
        let b = other.luminance
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }

    static let black = AppRGBA(red: 0, green: 0, blue: 0)
    static let white = AppRGBA(red: 1, green: 1, blue: 1)
}