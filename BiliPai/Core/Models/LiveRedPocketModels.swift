import Foundation

/// 直播间天选红包（适配上游 LiveRedPocketInfo / parseLiveRedPocketInfo）
struct LiveRedPocketInfo: Identifiable {
    var id: Int64 { lotId }
    let lotId: Int64
    let senderName: String
    let danmu: String
    let h5Url: String
    let awardsText: String
    let totalPrice: Int
    let userStatus: Int
    let remainingSeconds: Int
}
