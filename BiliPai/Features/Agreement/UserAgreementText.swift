import Foundation

/// 上游 UserAgreementText.kt 的 Swift 对照：启动协议分节与版本控制。
struct UserAgreementSection: Identifiable, Equatable {
    var id: String { title }
    let title: String
    let bodyLines: [String]
    let introducedVersion: Int

    init(title: String, bodyLines: [String], introducedVersion: Int = 1) {
        self.title = title
        self.bodyLines = bodyLines
        self.introducedVersion = introducedVersion
    }
}

enum UserAgreementText {
    static let version = 2
    static let title = "BiliPai 用户协议与隐私政策"
    static let readToEnd = "— 已阅读至协议末尾 —"
    static let readToEndAction = "请阅读至协议末尾"
    static let agreeContinue = "同意并继续"
    static let declineExit = "不同意并退出"
    static let telemetrySectionTitle = "诊断与统计偏好（可选）"
    static let telemetrySectionHint = "可按需开启或关闭，之后随时可在「设置」中调整。"
    static let crashTrackingTitle = "启用崩溃追踪"
    static let crashTrackingSubtitle = "崩溃时在本机记录错误日志，帮助后续排查问题"
    static let analyticsTitle = "匿名使用统计"
    static let analyticsSubtitle = "记录匿名基础功能统计偏好，不含个人身份信息"

    static let sections: [UserAgreementSection] = [
        UserAgreementSection(
            title: "一、软件性质与开源协议",
            bodyLines: [
                "BiliPai 是一款基于 GNU GPL v3 协议开源的第三方哔哩哔哩客户端，源代码可在项目仓库（https://github.com/jay3-yy/BiliPai 及本移植仓库）公开获取。本应用与上海幻电信息科技有限公司（哔哩哔哩）无任何隶属、合作或授权关系，哔哩哔哩及相关名称、标识的权利归其各自权利人所有。本应用按“现状”提供，适用 GPL v3 的全部条款：在遵守 GPL v3 的前提下，您可自由使用、修改和再分发本应用；除 GPL v3 明文规定外，本应用不提供任何明示或默示的担保。您继续使用即表示同时接受本协议与 GPL v3 开源协议。",
                "本应用是完全免费的软件：任何渠道均不得单独出售、付费下载、捆绑收费或以牟利为目的进行分发。任何个人或组织均有权依据 GPL v3 从项目仓库免费获取完整源代码；如您是通过付费途径获得本应用的，您已遭受倒卖行为，请勿相信此类商业宣传，并可向项目仓库举报相关售卖渠道。"
            ]
        ),
        UserAgreementSection(
            title: "二、隐私与数据处理",
            bodyLines: [
                "1. 本应用不设任何开发者服务器，不收集、不上传您的个人身份信息、浏览记录或登录凭据。",
                "2. 登录凭据（即登录后由哔哩哔哩下发的 Cookie（SESSDATA、bili_jct 等）与访问令牌（access_token 等））仅保存在您的设备本地应用沙盒中，卸载应用即随之删除。本应用不会将这些凭据提供给任何第三方。",
                "3. 应用运行中产生的网络请求（视频流、弹幕、评论、用户信息等）均由您的设备直接发往哔哩哔哩官方接口，请求内容与频率由您的使用行为决定，哔哩哔哩对您请求数据的处理行为适用其自身的隐私政策。",
                "4. 当前 iOS 版本未集成 Firebase、Crashlytics、Analytics 等第三方统计或崩溃上报 SDK；下方「诊断与统计偏好」仅保存本机开关，不会自动上传任何数据。若后续版本加入诊断上传，将先更新本协议并重新征求您的同意。",
                "5. 若使用设备间传输（登录会话、设置或插件二维码互传），内容应仅在您本人信任的设备之间使用。",
                "6. 手机号、短信验证码与账号密码仅在您主动执行登录操作时，经加密后直接提交给哔哩哔哩官方登录接口用于完成登录；本应用不记录、不存储、不上传这些信息（登录成功后的会话凭据按本条第 2 款仅存于本机）。验证码短信由哔哩哔哩发送，本应用不会将其用于任何其他用途。"
            ]
        ),
        UserAgreementSection(
            title: "三、AI 助手问答与隐私声明（重点说明）",
            bodyLines: [
                "1. BiliPai 仅在本地提供 AI 助手的交互界面与配置入口，不运营、不托管任何 AI 模型服务，也不会中转、收集或留存您的 AI 对话记录。您使用 AI 助手（包括设置助手、视频问答及其他 AI 功能）时输入的提问内容、附带的上下文信息及请求数据，均由您的设备直接发送至您自行选择或配置的第三方 AI 服务提供商（如对应大模型公司、API 服务商或自建服务）。",
                "2. 通过 AI 助手产生的一切问答内容、生成结果、隐私数据处理（包括但不限于数据的收集、存储、使用、留存及模型训练）以及相关的安全、合规、计费或服务可用性问题，均与 BiliPai 及其开发者无关，由您所选用的对应 AI 服务公司/提供方依据其自身的隐私政策与服务条款独立负责。BiliPai 不对任何第三方 AI 服务或生成内容提供担保或承担责任。",
                "3. 您在应用内配置的 API Key 及相关认证信息仅保存在您的设备本地，不会上传至 BiliPai。请在使用 AI 助手前仔细阅读并评估对应公司的隐私政策，切勿在 AI 对话中主动输入账号密码、登录凭据、个人敏感隐私或机密信息。"
            ],
            introducedVersion: 2
        ),
        UserAgreementSection(
            title: "四、扫码登录与账号风险",
            bodyLines: [
                "1. 扫码登录（TV 端二维码）与扫码授权（确认网页/TV 端登录请求）会将您 B 站账号的登录能力授予相关设备。请确认发起登录请求的设备属于您本人或您信任的人；确认授权前请核对登录地点与设备信息。",
                "2. 第三方客户端对 B 站接口的访问不在哔哩哔哩官方保障范围内，可能与其用户协议或服务条款存在冲突。使用本应用登录存在账号风控、功能受限乃至封禁的潜在风险，该风险由您自行评估并承担。",
                "3. 扫描来路不明的二维码可能将您的账号登录能力授予攻击者设备，造成账号被盗。请勿扫描任何来源不明的二维码。"
            ]
        ),
        UserAgreementSection(
            title: "五、用户行为与责任",
            bodyLines: [
                "1. 您应遵守所在地区的法律法规及哔哩哔哩的用户协议，不得利用本应用从事任何违法或侵权行为。",
                "2. 未成年人应在监护人指导下使用本应用。",
                "3. 本应用仅供学习交流与个人使用，因使用本应用产生的一切后果由您自行承担。"
            ]
        ),
        UserAgreementSection(
            title: "六、协议的生效与变更",
            bodyLines: [
                "本协议在您首次启动本应用并确认同意后生效。开发者有权根据法律法规变化、产品更新或运营需要随时对本协议进行修改、补充或更新，修改后的协议将随应用版本发布并在应用内展示；协议更新后应用会重新征求您的同意。若您不同意更新后的协议，应立即停止使用并卸载本应用；若您在协议更新后继续使用本应用，即视为您已接受修改后的协议。请您定期查阅本协议以了解最新内容。"
            ]
        )
    ]
}
