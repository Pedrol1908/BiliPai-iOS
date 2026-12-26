import WidgetKit
import SwiftUI

struct BiliPaiWidgetEntry: TimelineEntry {
    let date: Date
    let headline: String
    let subtitle: String
}

struct BiliPaiWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> BiliPaiWidgetEntry {
        BiliPaiWidgetEntry(date: Date(), headline: "BiliPai", subtitle: "原生哔哩哔哩客户端")
    }

    func getSnapshot(in context: Context, completion: @escaping (BiliPaiWidgetEntry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<BiliPaiWidgetEntry>) -> Void) {
        let entry = BiliPaiWidgetEntry(date: Date(), headline: "BiliPai", subtitle: "打开继续观看 · 直播 · 番剧")
        completion(Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(3600))))
    }
}

struct BiliPaiWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: BiliPaiWidgetEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(LinearGradient(colors: [Color(red: 0.984, green: 0.447, blue: 0.600), Color(red: 0, green: 0.682, blue: 0.925)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 26, height: 26)
                    .overlay(Image(systemName: "play.fill").font(.caption).foregroundStyle(.white))
                Text(entry.headline).font(.headline).foregroundStyle(.primary)
                Spacer()
            }
            if family == .systemMedium {
                Text(entry.subtitle).font(.caption).foregroundStyle(.secondary)
                HStack(spacing: 8) {
                    chip("首页", "house.fill")
                    chip("直播", "antenna.radiowaves.left.and.right")
                    chip("番剧", "tv.fill")
                }
            } else {
                Text("首页 · 直播 · 番剧").font(.caption2).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .widgetBackground(Color(.systemBackground))
    }

    private func chip(_ title: String, _ icon: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.caption2)
            Text(title).font(.caption2.weight(.medium))
        }
        .padding(.horizontal, 8).padding(.vertical, 5)
        .background(Color(red: 0.984, green: 0.447, blue: 0.600).opacity(0.14), in: Capsule())
    }
}

extension View {
    @ViewBuilder
    func widgetBackground(_ backgroundView: some View) -> some View {
        if #available(iOS 17.0, *) {
            containerBackground(backgroundView, for: .widget)
        } else {
            background(backgroundView)
        }
    }
}

@main
struct BiliPaiWidgetBundle: WidgetBundle {
    var body: some Widget {
        BiliPaiHomeWidget()
    }
}

struct BiliPaiHomeWidget: Widget {
    let kind = "BiliPaiHomeWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: BiliPaiWidgetProvider()) { entry in
            BiliPaiWidgetView(entry: entry)
        }
        .configurationDisplayName("BiliPai")
        .description("快速打开 BiliPai 首页、直播与番剧")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}