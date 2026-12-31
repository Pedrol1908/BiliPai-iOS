import Foundation

/// 上游 DonationQrResource.kt 的 Swift 对照：赞赏码渠道与资源名映射。
enum DonationPaymentChannel: Equatable { case alipay, wechat, wechatAlt }

enum DonationQrResource {
    static func donationQrResourceName(channel: DonationPaymentChannel = .alipay) -> String {
        switch channel {
        case .alipay: return "author_qr_alipay"
        case .wechat: return "sponsor_qr_wechat_alt"
        case .wechatAlt: return "author_qr_wechat"
        }
    }
}