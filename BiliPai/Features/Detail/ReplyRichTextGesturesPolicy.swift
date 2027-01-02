import Foundation

/// 上游 video/ui/components/ReplyRichTextGestures.kt 的 Swift 对照：评论富文本点击（剥离 LinkAnnotation 避免内置触控扩展区吞掉普通文字点击，保留基础样式；链接命中按片段范围判定）。
struct ReplyRichTextLinkRange: Equatable {
    var start: Int
    var end: Int
    var url: String
}

func shouldStripReplyLinkAnnotationsForText(hasLinkAnnotations: Bool) -> Bool { hasLinkAnnotations }

func resolveReplyLinkHit(urls: [ReplyRichTextLinkRange], characterOffset: Int, containerWidth: Float) -> String? {
    guard containerWidth > 0 else { return nil }
    return urls.first { characterOffset >= $0.start && characterOffset < $0.end }?.url
}

func resolveReplyLinkHitTimeoutOutcome(foundUrl: String?) -> String { foundUrl == nil ? "MISS" : foundUrl! }

func shouldPreserveBaseStyleWhenStrippingLinks() -> Bool { true }