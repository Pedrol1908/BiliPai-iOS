import SwiftUI

// MARK: - 视觉令牌
enum BiliPalette {
    static let rose = Color(red: 0.984, green: 0.447, blue: 0.600)
    static let sky = Color(red: 0.000, green: 0.682, blue: 0.925)
    static let violet = Color(red: 0.545, green: 0.361, blue: 0.965)
    static let subtle = Color.secondary
    static let brandGradient = LinearGradient(colors: [rose, sky], startPoint: .topLeading, endPoint: .bottomTrailing)
    static let warmGradient = LinearGradient(colors: [rose.opacity(0.22), sky.opacity(0.12)], startPoint: .topLeading, endPoint: .bottomTrailing)
}

// MARK: - 液态玻璃表面（iOS 26+ 真玻璃，低版本自动回退）
struct GlassSurface: ViewModifier {
    var radius: CGFloat = 18
    var tintOpacity: Double = 0.85
    func body(content: Content) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            content.glassEffect(.regular, in: .rect(cornerRadius: radius))
        } else {
            content.background {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(.ultraThinMaterial.opacity(tintOpacity))
            }
        }
        #else
        content.background {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(.ultraThinMaterial.opacity(tintOpacity))
        }
        #endif
    }
}

extension View {
    func glassSurface(radius: CGFloat = 18, tintOpacity: Double = 0.85) -> some View {
        modifier(GlassSurface(radius: radius, tintOpacity: tintOpacity))
    }
}

// MARK: - 通用组件
struct PillTag: View {
    let text: String
    var tint: Color = BiliPalette.rose
    var body: some View {
        Text(text)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(tint)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(tint.opacity(0.14), in: Capsule())
    }
}

struct MetricText: View {
    let symbol: String
    let value: String
    var body: some View {
        Label(value, systemImage: symbol)
            .font(.caption)
            .foregroundStyle(.secondary)
            .labelStyle(.titleAndIcon)
    }
}

struct PosterImage: View {
    let url: String?
    var ratio: CGFloat = 16 / 9
    var cornerRadius: CGFloat = 12
    var body: some View {
        Group {
            if let url, let link = URL(string: url) {
                AsyncImage(url: link) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    case .failure:
                        placeholder
                    case .empty:
                        ZStack { placeholder; ProgressView().tint(.white) }
                    @unknown default:
                        placeholder
                    }
                }
            } else {
                placeholder
            }
        }
        .aspectRatio(ratio, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous).stroke(.white.opacity(0.08), lineWidth: 0.5))
    }
    private var placeholder: some View {
        Rectangle().fill(BiliPalette.warmGradient)
    }
}

struct FeedStateView: View {
    let message: String
    let retry: (() -> Void)?
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 32))
                .foregroundStyle(BiliPalette.rose)
            Text(message).font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
            if let retry {
                Button("重试", action: retry).buttonStyle(.borderedProminent).tint(BiliPalette.rose)
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity)
    }
}

func compactCount(_ value: Int) -> String {
    if value >= 100_000_000 { return String(format: "%.1f亿", Double(value) / 100_000_000) }
    if value >= 10_000 { return String(format: "%.1f万", Double(value) / 10_000) }
    return "\(value)"
}

func videoDuration(_ seconds: Int) -> String {
    let m = seconds / 60
    let s = seconds % 60
    return String(format: "%02d:%02d", m, s)
}