import Foundation

struct APIEnvelope<T: Decodable>: Decodable {
    let code: Int
    let message: String?
    let data: T?
}

enum BiliError: LocalizedError {
    case api(code: Int, message: String)
    case transport(String)
    case decoding(String)
    var errorDescription: String? {
        switch self {
        case .api(let code, let message): return "B站接口 \(code)：\(message.isEmpty ? "请求失败" : message)"
        case .transport(let s): return "网络异常：\(s)"
        case .decoding(let s): return "数据解析失败：\(s)"
        }
    }
}

/// 唯一网络出口：统一拼参数、签名、注入 Cookie、解信封
final class BiliTransport {
    let vault: CredentialVault
    let signer = WBISigner()
    private let session: URLSession
    private let decoder: JSONDecoder
    private let baseURL = URL(string: "https://api.bilibili.com")!

    init(vault: CredentialVault) {
        self.vault = vault
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 15
        config.timeoutIntervalForResource = 30
        config.requestCachePolicy = .returnCacheDataElseLoad
        self.session = URLSession(configuration: config)
        let d = JSONDecoder()
        d.keyDecodingStrategy = .convertFromSnakeCase
        self.decoder = d
    }

    func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
        try decoder.decode(type, from: data)
    }

    @discardableResult
    func request<T: Decodable>(
        _ path: String,
        params: [(String, String)] = [],
        wbi: Bool = false,
        acceptsNotLoggedIn: Bool = false
    ) async throws -> T {
        let finalParams = wbi ? signer.signed(params) : params
        let url = wbi ? buildWBIURL(path: path, params: finalParams) : buildURL(path: path, params: finalParams)
        var req = URLRequest(url: url)
        req.httpMethod = "GET"
        req.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1", forHTTPHeaderField: "User-Agent")
        req.setValue("https://www.bilibili.com/", forHTTPHeaderField: "Referer")
        req.setValue("https://www.bilibili.com", forHTTPHeaderField: "Origin")
        req.setValue("application/json, text/plain, */*", forHTTPHeaderField: "Accept")
        let cookie = vault.cookieHeader
        if !cookie.isEmpty { req.setValue(cookie, forHTTPHeaderField: "Cookie") }

        let (data, response) = try await session.data(for: req)
        if let http = response as? HTTPURLResponse {
            vault.absorbSetCookie(from: http)
            guard (200..<300).contains(http.statusCode) else {
                throw BiliError.transport("HTTP \(http.statusCode)")
            }
        }
        let envelope: APIEnvelope<T>
        do {
            envelope = try decoder.decode(APIEnvelope<T>.self, from: data)
        } catch {
            throw BiliError.decoding(error.localizedDescription)
        }
        if envelope.code != 0 && !(acceptsNotLoggedIn && envelope.code == -101) {
            throw BiliError.api(code: envelope.code, message: envelope.message ?? "")
        }
        guard let value = envelope.data else {
            throw BiliError.decoding("data 为空（code=\(envelope.code)）")
        }
        return value
    }

    func fetchData(_ path: String, params: [(String, String)] = []) async throws -> Data {
        let url = path.hasPrefix("http") ? buildAbsoluteURL(path, params: params) : buildURL(path: path, params: params)
        var req = URLRequest(url: url)
        req.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15", forHTTPHeaderField: "User-Agent")
        req.setValue("https://www.bilibili.com/", forHTTPHeaderField: "Referer")
        let cookie = vault.cookieHeader
        if !cookie.isEmpty { req.setValue(cookie, forHTTPHeaderField: "Cookie") }
        let (data, response) = try await session.data(for: req)
        if let http = response as? HTTPURLResponse {
            vault.absorbSetCookie(from: http)
            guard (200..<300).contains(http.statusCode) else { throw BiliError.transport("HTTP \(http.statusCode)") }
        }
        return data
    }

    private func buildURL(path: String, params: [(String, String)]) -> URL {
        let clean = path.hasPrefix("/") ? String(path.dropFirst()) : path
        var comps = URLComponents(url: baseURL.appendingPathComponent(clean), resolvingAgainstBaseURL: false)!
        comps.queryItems = params.map { URLQueryItem(name: $0.0, value: $0.1) }
        return comps.url!
    }

    /// wbi 签名要求 URL 上的编码串与签名串完全一致，直接用 percentEncodedQuery 避免 URLQueryItem 二次编码差异
    private func buildWBIURL(path: String, params: [(String, String)]) -> URL {
        let clean = path.hasPrefix("/") ? String(path.dropFirst()) : path
        var comps = URLComponents(url: baseURL.appendingPathComponent(clean), resolvingAgainstBaseURL: false)!
        comps.percentEncodedQuery = params.map { "\($0.0)=\(WBISigner.encoded($0.1))" }.joined(separator: "&")
        return comps.url!
    }

    private func buildAbsoluteURL(_ string: String, params: [(String, String)]) -> URL {
        var comps = URLComponents(string: string)!
        comps.queryItems = (comps.queryItems ?? []) + params.map { URLQueryItem(name: $0.0, value: $0.1) }
        return comps.url!
    }

    @discardableResult
    func requestAbsolute<T: Decodable>(_ urlString: String, params: [(String, String)] = [], wbi: Bool = false) async throws -> T {
        let finalParams = wbi ? signer.signed(params) : params
        let url: URL
        if wbi {
            var comps = URLComponents(string: urlString)!
            comps.percentEncodedQuery = finalParams.map { "\($0.0)=\(WBISigner.encoded($0.1))" }.joined(separator: "&")
            url = comps.url!
        } else {
            url = buildAbsoluteURL(urlString, params: params)
        }
        var req = URLRequest(url: url)
        req.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15", forHTTPHeaderField: "User-Agent")
        req.setValue("https://www.bilibili.com/", forHTTPHeaderField: "Referer")
        let cookie = vault.cookieHeader
        if !cookie.isEmpty { req.setValue(cookie, forHTTPHeaderField: "Cookie") }
        let (data, response) = try await session.data(for: req)
        if let http = response as? HTTPURLResponse {
            vault.absorbSetCookie(from: http)
            guard (200..<300).contains(http.statusCode) else { throw BiliError.transport("HTTP \(http.statusCode)") }
        }
        let envelope: APIEnvelope<T>
        do { envelope = try decoder.decode(APIEnvelope<T>.self, from: data) }
        catch { throw BiliError.decoding(error.localizedDescription) }
        if envelope.code != 0 { throw BiliError.api(code: envelope.code, message: envelope.message ?? "") }
        guard let value = envelope.data else { throw BiliError.decoding("data 为空（code=\(envelope.code)）") }
        return value
    }

    /// 表单 POST（点赞/投币/收藏/关注/发弹幕等动作接口通常返回 data=null，code=0 即成功）
    @discardableResult
    func postForm(_ path: String, params: [(String, String)], wbi: Bool = false) async throws -> EmptyPayload {
        let finalParams = wbi ? signer.signed(params) : params
        let url = path.hasPrefix("http") ? buildAbsoluteURL(path, params: []) : buildURL(path: path, params: [])
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        req.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15", forHTTPHeaderField: "User-Agent")
        req.setValue("https://www.bilibili.com/", forHTTPHeaderField: "Referer")
        let cookie = vault.cookieHeader
        if !cookie.isEmpty { req.setValue(cookie, forHTTPHeaderField: "Cookie") }
        req.httpBody = Data(finalParams.map { "\($0.0)=\(WBISigner.encoded($0.1))" }.joined(separator: "&").utf8)
        let (data, response) = try await session.data(for: req)
        if let http = response as? HTTPURLResponse {
            vault.absorbSetCookie(from: http)
            guard (200..<300).contains(http.statusCode) else { throw BiliError.transport("HTTP \(http.statusCode)") }
        }
        let envelope: APIEnvelope<EmptyPayload>
        do { envelope = try decoder.decode(APIEnvelope<EmptyPayload>.self, from: data) }
        catch { throw BiliError.decoding(error.localizedDescription) }
        if envelope.code != 0 { throw BiliError.api(code: envelope.code, message: envelope.message ?? "") }
        return envelope.data ?? EmptyPayload()
    }

    /// 表单 POST 返回原始 Data（用于返回结构不固定/需手动校验 code 的接口，如直播弹幕发送）
    func postFormRaw(_ path: String, params: [(String, String)], wbi: Bool = false) async throws -> Data {
        let finalParams = wbi ? signer.signed(params) : params
        let url = path.hasPrefix("http") ? buildAbsoluteURL(path, params: []) : buildURL(path: path, params: [])
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        req.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15", forHTTPHeaderField: "User-Agent")
        req.setValue("https://live.bilibili.com/", forHTTPHeaderField: "Referer")
        let cookie = vault.cookieHeader
        if !cookie.isEmpty { req.setValue(cookie, forHTTPHeaderField: "Cookie") }
        req.httpBody = Data(finalParams.map { "\($0.0)=\(WBISigner.encoded($0.1))" }.joined(separator: "&").utf8)
        let (data, response) = try await session.data(for: req)
        if let http = response as? HTTPURLResponse {
            vault.absorbSetCookie(from: http)
            guard (200..<300).contains(http.statusCode) else { throw BiliError.transport("HTTP \(http.statusCode)") }
        }
        return data
    }

    /// 表单 POST 并解码业务 data（如视频笔记保存返回 note_id）
    func postFormDecoding<T: Decodable>(_ path: String, params: [(String, String)]) async throws -> T {
        let url = path.hasPrefix("http") ? buildAbsoluteURL(path, params: []) : buildURL(path: path, params: [])
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        req.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15", forHTTPHeaderField: "User-Agent")
        req.setValue("https://www.bilibili.com/", forHTTPHeaderField: "Referer")
        let cookie = vault.cookieHeader
        if !cookie.isEmpty { req.setValue(cookie, forHTTPHeaderField: "Cookie") }
        req.httpBody = Data(params.map { "\($0.0)=\(WBISigner.encoded($0.1))" }.joined(separator: "&").utf8)
        let (data, response) = try await session.data(for: req)
        if let http = response as? HTTPURLResponse {
            vault.absorbSetCookie(from: http)
            guard (200..<300).contains(http.statusCode) else { throw BiliError.transport("HTTP \(http.statusCode)") }
        }
        let envelope: APIEnvelope<T>
        do { envelope = try decoder.decode(APIEnvelope<T>.self, from: data) }
        catch { throw BiliError.decoding(error.localizedDescription) }
        if envelope.code != 0 { throw BiliError.api(code: envelope.code, message: envelope.message ?? "") }
        guard let value = envelope.data else { throw BiliError.decoding("data 为空（code=\(envelope.code)）") }
        return value
    }

    /// multipart 文件上传，返回原始 Data（动态/评论图片上传等）
    func postMultipartFileRaw(_ path: String, fields: [(String, String)], fileField: String, fileName: String, mimeType: String, fileData: Data) async throws -> Data {
        let boundary = "----BiliPaiBoundary\(UUID().uuidString)"
        var body = Data()
        for (name, value) in fields {
            body.append(Data("--\(boundary)\r\n".utf8))
            body.append(Data("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n".utf8))
            body.append(Data("\(value)\r\n".utf8))
        }
        body.append(Data("--\(boundary)\r\n".utf8))
        body.append(Data("Content-Disposition: form-data; name=\"\(fileField)\"; filename=\"\(fileName)\"\r\n".utf8))
        body.append(Data("Content-Type: \(mimeType)\r\n\r\n".utf8))
        body.append(fileData)
        body.append(Data("\r\n--\(boundary)--\r\n".utf8))
        let url = path.hasPrefix("http") ? buildAbsoluteURL(path, params: []) : buildURL(path: path, params: [])
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        req.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15", forHTTPHeaderField: "User-Agent")
        req.setValue("https://www.bilibili.com/", forHTTPHeaderField: "Referer")
        let cookie = vault.cookieHeader
        if !cookie.isEmpty { req.setValue(cookie, forHTTPHeaderField: "Cookie") }
        req.httpBody = body
        let (data, response) = try await session.data(for: req)
        if let http = response as? HTTPURLResponse {
            vault.absorbSetCookie(from: http)
            guard (200..<300).contains(http.statusCode) else { throw BiliError.transport("HTTP \(http.statusCode)") }
        }
        return data
    }

    /// multipart/form-data POST（纯文本动态发布等接口）
    func postMultipart(_ path: String, fields: [(String, String)]) async throws -> EmptyPayload {
        let boundary = "----BiliPaiBoundary\(UUID().uuidString)"
        var body = Data()
        for (name, value) in fields {
            body.append(Data("--\(boundary)\r\n".utf8))
            body.append(Data("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n".utf8))
            body.append(Data("\(value)\r\n".utf8))
        }
        body.append(Data("--\(boundary)--\r\n".utf8))
        let url = path.hasPrefix("http") ? buildAbsoluteURL(path, params: []) : buildURL(path: path, params: [])
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        req.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15", forHTTPHeaderField: "User-Agent")
        req.setValue("https://www.bilibili.com/", forHTTPHeaderField: "Referer")
        let cookie = vault.cookieHeader
        if !cookie.isEmpty { req.setValue(cookie, forHTTPHeaderField: "Cookie") }
        req.httpBody = body
        let (data, response) = try await session.data(for: req)
        if let http = response as? HTTPURLResponse {
            vault.absorbSetCookie(from: http)
            guard (200..<300).contains(http.statusCode) else { throw BiliError.transport("HTTP \(http.statusCode)") }
        }
        let envelope: APIEnvelope<EmptyPayload>
        do { envelope = try decoder.decode(APIEnvelope<EmptyPayload>.self, from: data) }
        catch { throw BiliError.decoding(error.localizedDescription) }
        if envelope.code != 0 { throw BiliError.api(code: envelope.code, message: envelope.message ?? "") }
        return envelope.data ?? EmptyPayload()
    }

    /// JSON body POST（动态点赞等新版接口要求 JSON 请求体）
    @discardableResult
    func postJSON(_ path: String, query: [(String, String)], body: [String: Any], wbi: Bool = false) async throws -> EmptyPayload {
        let finalQuery = wbi ? signer.signed(query) : query
        let url: URL
        if path.hasPrefix("http") {
            url = buildAbsoluteURL(path, params: finalQuery)
        } else if wbi {
            url = buildWBIURL(path: path, params: finalQuery)
        } else {
            url = buildURL(path: path, params: finalQuery)
        }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json; charset=utf-8", forHTTPHeaderField: "Content-Type")
        req.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15", forHTTPHeaderField: "User-Agent")
        req.setValue("https://www.bilibili.com/", forHTTPHeaderField: "Referer")
        let cookie = vault.cookieHeader
        if !cookie.isEmpty { req.setValue(cookie, forHTTPHeaderField: "Cookie") }
        req.httpBody = try JSONSerialization.data(withJSONObject: body, options: [])
        let (data, response) = try await session.data(for: req)
        if let http = response as? HTTPURLResponse {
            vault.absorbSetCookie(from: http)
            guard (200..<300).contains(http.statusCode) else { throw BiliError.transport("HTTP \(http.statusCode)") }
        }
        let envelope: APIEnvelope<EmptyPayload>
        do { envelope = try decoder.decode(APIEnvelope<EmptyPayload>.self, from: data) }
        catch { throw BiliError.decoding(error.localizedDescription) }
        if envelope.code != 0 { throw BiliError.api(code: envelope.code, message: envelope.message ?? "") }
        return envelope.data ?? EmptyPayload()
    }
}