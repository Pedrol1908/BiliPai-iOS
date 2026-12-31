import Foundation
import Combine

/// 上游 UserAgreementStore.kt 的 Swift 对照：按协议版本控制首次启动门禁。
final class UserAgreementStore: ObservableObject {
    static let shared = UserAgreementStore()

    private let defaults: UserDefaults
    private let acceptedVersionKey = "bilipai.agreement.acceptedVersion"

    @Published private(set) var acceptedVersion: Int

    var isAccepted: Bool { !Self.requiresAgreement(acceptedVersion: acceptedVersion) }
    var hasPreviousAgreement: Bool { acceptedVersion > 0 }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.acceptedVersion = defaults.integer(forKey: acceptedVersionKey)
    }

    static func requiresAgreement(acceptedVersion: Int) -> Bool {
        acceptedVersion < UserAgreementText.version
    }

    static func isNewSince(acceptedVersion: Int, section: UserAgreementSection) -> Bool {
        acceptedVersion > 0
            && section.introducedVersion > acceptedVersion
            && section.introducedVersion <= UserAgreementText.version
    }

    func isNewSection(_ section: UserAgreementSection) -> Bool {
        Self.isNewSince(acceptedVersion: acceptedVersion, section: section)
    }

    @discardableResult
    func accept(choice: UserAgreementTelemetryChoice) -> Bool {
        UserAgreementTelemetryPolicy.save(choice, defaults: defaults)
        defaults.set(UserAgreementText.version, forKey: acceptedVersionKey)
        acceptedVersion = UserAgreementText.version
        return isAccepted
    }

    /// 仅用于测试或用户主动重置协议状态。
    func revokeForTesting() {
        defaults.removeObject(forKey: acceptedVersionKey)
        acceptedVersion = 0
    }
}
