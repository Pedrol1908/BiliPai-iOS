import Foundation

/// 私信分享联系人（适配上游 MessageShareGrpcRepository.MessageShareTarget）
struct MessageShareTarget: Identifiable, Hashable {
    var id: Int64 { mid }
    let mid: Int64
    let name: String
    let avatarUrl: String
}
