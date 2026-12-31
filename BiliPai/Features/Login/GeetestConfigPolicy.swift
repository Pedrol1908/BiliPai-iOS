import Foundation

/// 上游 GeetestConfigPolicy.kt 的 Swift 对照：解析极验配置并补全网页参数。
enum GeetestConfigError: Error, LocalizedError, Equatable {
    case rejected(String)
    case missingData
    case invalidJSON

    var errorDescription: String? {
        switch self {
        case .rejected(let reason): return "极验配置服务拒绝请求: \(reason)"
        case .missingData: return "极验配置缺少 data"
        case .invalidJSON: return "极验配置解析失败"
        }
    }
}

enum GeetestConfigPolicy {
    static func parseGeetestConfig(raw: String, gt: String, challenge: String) throws -> String {
        var payload = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if payload.hasPrefix("(") { payload.removeFirst() }
        if payload.hasSuffix(")") { payload.removeLast() }
        guard let data = payload.data(using: .utf8),
              let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw GeetestConfigError.invalidJSON
        }
        let status = (root["status"] as? String) ?? ""
        if status != "success" {
            let reason = [root["error"] as? String, root["message"] as? String]
                .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
                .first { !$0.isEmpty } ?? (status.isEmpty ? "缺少状态" : status)
            throw GeetestConfigError.rejected(reason)
        }
        guard var dataObject = root["data"] as? [String: Any] else { throw GeetestConfigError.missingData }
        dataObject["gt"] = gt
        dataObject["challenge"] = challenge
        dataObject["offline"] = false
        dataObject["new_captcha"] = true
        dataObject["product"] = "bind"
        dataObject["width"] = "100%"
        dataObject["https"] = true
        dataObject["protocol"] = "https://"
        let output = try JSONSerialization.data(withJSONObject: dataObject, options: [])
        return String(data: output, encoding: .utf8) ?? "{}"
    }
}
