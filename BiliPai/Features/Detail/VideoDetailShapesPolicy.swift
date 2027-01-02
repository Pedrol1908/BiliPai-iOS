import Foundation

/// 上游 video/ui/VideoDetailShapes.kt 的 Swift 对照：详情语义形状 token（Material 3 用原生形状尺度，Miuix 用容器 token）。
enum VideoDetailShapeToken: String, Equatable {
    case contentCard = "contentCard"
    case media = "media"
    case field = "field"
    case leadingIcon = "leadingIcon"
    case compactIcon = "compactIcon"
    case action = "action"
}

enum VideoDetailShapeStyle: String, Equatable {
    case material3, miuix
}

/// 返回语义形状名（由 UI 层按 Material/Miuix token 映射为实际 Shape）。
func resolveVideoDetailShapeToken(_ token: VideoDetailShapeToken, style: VideoDetailShapeStyle) -> String {
    switch token {
    case .contentCard: return style == .material3 ? "material.shapes.large" : "appShapes.container.Card"
    case .media, .field: return style == .material3 ? "material.shapes.medium" : "appShapes.container.Field"
    case .leadingIcon: return style == .material3 ? "material.shapes.medium" : "appShapes.container.Chip"
    case .compactIcon: return style == .material3 ? "material.shapes.small" : "appShapes.container.Chip"
    case .action: return style == .material3 ? "material.shapes.extraLarge" : "appShapes.container.Card"
    }
}

func resolveVideoDetailShapes(style: VideoDetailShapeStyle) -> [VideoDetailShapeToken: String] {
    Dictionary(uniqueKeysWithValues: [VideoDetailShapeToken.contentCard, .media, .field, .leadingIcon, .compactIcon, .action].map { ($0, resolveVideoDetailShapeToken($0, style: style)) })
}