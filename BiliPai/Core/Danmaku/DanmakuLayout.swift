import SwiftUI

struct DanmakuLane: Identifiable {
    let id: Int64
    let text: String
    let color: Color
    let fontSize: CGFloat
    let start: TimeInterval
    let end: TimeInterval
    let lane: Int
    let style: Int
    let lineHeight: Double

    static func color(from value: UInt32) -> Color {
        let r = Double((value >> 16) & 0xFF) / 255.0
        let g = Double((value >> 8) & 0xFF) / 255.0
        let b = Double(value & 0xFF) / 255.0
        return Color(red: r, green: g, blue: b)
    }
}

enum DanmakuScheduler {
    static func build(
        _ items: [DanmakuItem],
        width: CGFloat,
        height: CGFloat = 220,
        speed: Double = 1.0,
        fontScale: Double = 1.0,
        areaRatio: Double = 0.5,
        lineHeight: Double = 1.2,
        staticDuration: Double = 4.0,
        staticToScroll: Bool = false,
        massiveMode: Bool = false
    ) -> [DanmakuLane] {
        let clampedArea = min(max(areaRatio, 0.125), 1.0)
        let clampedLine = min(max(lineHeight, 1.0), 2.0)
        let usableHeight = max(40, height * CGFloat(clampedArea))
        let lanePitch = CGFloat(25 * clampedLine + 6)
        // 海量模式适当增加轨道数量（缩短轨道间距，最多 1.35 倍）
        let effectivePitch = massiveMode ? lanePitch / 1.35 : lanePitch
        let scrollLanes = max(1, min(Int((width - 20) / 34), Int(usableHeight / effectivePitch)))
        let fixedLanes = max(1, min(massiveMode ? 6 : 4, Int(usableHeight / effectivePitch)))
        let fixedDuration = min(max(staticDuration, 1.0), 15.0)
        var scrollFree = Array(repeating: TimeInterval(0), count: scrollLanes)
        var topFree = Array(repeating: TimeInterval(0), count: fixedLanes)
        var bottomFree = Array(repeating: TimeInterval(0), count: fixedLanes)
        var result: [DanmakuLane] = []
        result.reserveCapacity(items.count)

        for item in items.sorted(by: { $0.progress < $1.progress }) {
            let start = TimeInterval(item.progress) / 1000.0
            let baseSize = Double(max(14, min(32, item.fontSize)))
            let size = CGFloat(max(12, min(44, baseSize * max(0.5, fontScale))))
            let estimated = CGFloat(item.content.count) * size * 0.95
            // 上游 staticDanmakuToScroll：顶部/底部弹幕可转为滚动弹幕处理与绘制
            let renderMode = staticToScroll && (item.mode == 4 || item.mode == 5) ? 1 : item.mode
            let isFixed = renderMode == 4 || renderMode == 5
            let duration = isFixed ? fixedDuration : (width + estimated) / (135.0 * max(0.5, speed))
            let free = renderMode == 5 ? topFree : (renderMode == 4 ? bottomFree : scrollFree)
            guard let idx = free.firstIndex(where: { $0 <= start }) else { continue }
            var updated = free
            updated[idx] = start + duration * (isFixed ? 1.0 : 0.72)
            if renderMode == 5 { topFree = updated }
            else if renderMode == 4 { bottomFree = updated }
            else { scrollFree = updated }
            result.append(DanmakuLane(
                id: item.id,
                text: item.content,
                color: DanmakuLane.color(from: item.color),
                fontSize: size,
                start: start,
                end: start + duration,
                lane: idx,
                style: renderMode,
                lineHeight: clampedLine
            ))
        }
        return result
    }
}

struct DanmakuCanvas: View {
    let lanes: [DanmakuLane]
    let currentTime: TimeInterval
    let opacity: Double

    var body: some View {
        Canvas { context, size in
            let width = size.width
            for lane in lanes where currentTime >= lane.start && currentTime <= lane.end {
                let fraction = (currentTime - lane.start) / max(0.01, lane.end - lane.start)
                let base = Text(lane.text)
                    .font(.system(size: lane.fontSize, weight: .semibold))
                let shadowText = base.foregroundColor(.black.opacity(0.8))
                let coloredText = base.foregroundColor(lane.color)
                let y: CGFloat
                let x: CGFloat
                let anchor: UnitPoint
                if lane.style == 5 {
                    y = 30 + CGFloat(lane.lane) * (lane.fontSize * CGFloat(lane.lineHeight) + 10)
                    x = width / 2
                    anchor = .center
                } else if lane.style == 4 {
                    y = size.height - 70 - CGFloat(lane.lane) * (lane.fontSize * CGFloat(lane.lineHeight) + 10)
                    x = width / 2
                    anchor = .center
                } else {
                    y = 30 + CGFloat(lane.lane) * (lane.fontSize * CGFloat(lane.lineHeight) + 6)
                    x = width - (width + 240) * CGFloat(fraction)
                    anchor = .leading
                }
                context.draw(shadowText, at: CGPoint(x: x + 0.8, y: y + 0.8), anchor: anchor)
                context.draw(coloredText, at: CGPoint(x: x, y: y), anchor: anchor)
            }
        }
        .opacity(opacity)
        .allowsHitTesting(false)
    }
}