import Foundation

/// 上游 dynamic/components/DynamicReserveCardSession.kt 的 Swift 对照：动态预约卡片提交会话与预约结果回写模型。
struct DynamicAdditionalText: Equatable {
    var text: String = ""
}

struct DynamicReserveButton: Equatable {
    var status: Int? = nil
    var text: String? = nil
}

struct DynamicReserveInfo: Equatable {
    var reserveTotal: Int? = nil
    var button: DynamicReserveButton? = nil
    var desc2: DynamicAdditionalText? = nil
}

struct DynamicReserveCard: Equatable {
    var reserve: DynamicReserveInfo? = nil
    var description: String = ""
    var badgeText: String = ""
}

struct DynamicReserveResult: Equatable {
    let reserveTotal: Int?
    let buttonStatus: Int?
    let description: String

    init(reserveTotal: Int? = nil, buttonStatus: Int? = nil, description: String = "") {
        self.reserveTotal = reserveTotal
        self.buttonStatus = buttonStatus
        self.description = description
    }
}

enum DynamicReserveOutcome: Equatable {
    case success(DynamicReserveResult)
    case failure(message: String?)
}

private func reserveDescription(_ reserve: DynamicReserveInfo) -> String {
    reserve.desc2?.text ?? ""
}

private func resolveDynamicCardButtonText(_ button: DynamicReserveButton?) -> String {
    button?.text ?? ""
}

func applyDynamicReserveResult(card: DynamicReserveCard, result: DynamicReserveResult?) -> DynamicReserveCard {
    guard let result, let reserve = card.reserve else { return card }
    var updatedReserve = reserve
    updatedReserve.reserveTotal = result.reserveTotal
    updatedReserve.button?.status = result.buttonStatus
    if !result.description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        var desc = updatedReserve.desc2 ?? DynamicAdditionalText()
        desc.text = result.description
        updatedReserve.desc2 = desc
    }
    let descriptionText = reserveDescription(updatedReserve)
    let badgeText = resolveDynamicCardButtonText(updatedReserve.button)
    var updatedCard = card
    updatedCard.reserve = updatedReserve
    if !descriptionText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { updatedCard.description = descriptionText }
    if !badgeText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { updatedCard.badgeText = badgeText }
    return updatedCard
}

final class DynamicReserveCardSession {
    private let seed: DynamicReserveCard
    private var active = true
    private(set) var submitting = false
    private(set) var errorMessage: String?
    private(set) var result: DynamicReserveResult?

    init(seed: DynamicReserveCard) {
        self.seed = seed
    }

    var shownCard: DynamicReserveCard {
        applyDynamicReserveResult(card: seed, result: result)
    }

    func begin() -> Bool {
        if !active || submitting { return false }
        submitting = true
        errorMessage = nil
        return true
    }

    func complete(_ outcome: DynamicReserveOutcome) -> Bool {
        if !active || !submitting { return false }
        submitting = false
        switch outcome {
        case .success(let value):
            result = value
            errorMessage = nil
        case .failure(let message):
            let trimmed = message?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            errorMessage = trimmed.isEmpty ? "预约操作失败" : trimmed
        }
        return true
    }

    func close() {
        active = false
    }
}