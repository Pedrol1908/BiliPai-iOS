import SwiftUI

struct TrendingKeyword: Codable, Identifiable {
    var id: String { keyword ?? show_name ?? UUID().uuidString }
    let keyword: String?
    let show_name: String?
    let icon: String?
}

struct TrendingList: Codable {
    let list: [TrendingKeyword]?
}

struct TrendingPayload: Codable {
    let trending: TrendingList?
}

extension BiliAPI {
    func hotSearchKeywords() async throws -> [TrendingKeyword] {
        if !transport.signer.isReady { await refreshWBI() }
        let payload: TrendingPayload = try await transport.request("/x/web-interface/wbi/search/square", params: [
            ("limit", "20")
        ], wbi: true)
        return payload.trending?.list ?? []
    }
}

struct HotSearchList: View {
    let api: BiliAPI
    let onPick: (String) -> Void
    @State private var keywords: [TrendingKeyword] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !keywords.isEmpty {
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill").foregroundStyle(BiliPalette.rose)
                    Text("bilibili 热搜").font(.subheadline.weight(.semibold))
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: 8)], spacing: 8) {
                    ForEach(Array(keywords.prefix(12).enumerated()), id: \.element.id) { index, item in
                        Button { onPick(item.show_name ?? item.keyword ?? "") } label: {
                            HStack(spacing: 6) {
                                Text("\(index + 1)").font(.caption2.weight(.bold)).foregroundStyle(index < 3 ? BiliPalette.rose : .secondary)
                                Text(item.show_name ?? item.keyword ?? "").font(.caption).lineLimit(1)
                                Spacer(minLength: 0)
                            }
                            .padding(.horizontal, 10).padding(.vertical, 7)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .task {
            if keywords.isEmpty { keywords = (try? await api.hotSearchKeywords()) ?? [] }
        }
    }
}