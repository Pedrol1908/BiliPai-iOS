import Foundation

/// 上游 LoginAppAuthPolicy.kt 的 Swift 对照：Android-HD 短信/密码登录参数构建（appkey/设备/预编码字段）。
let ANDROID_HD_APP_KEY = "dfca71928277209b"

func percentEncodeAppParam(_ value: String) -> String {
    let allowed = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_.~")
    return value.addingPercentEncoding(withAllowedCharacters: allowed) ?? value
}

private func androidLoginBaseParams(timestampSeconds: Int64) -> [String: String] {
    return [
        "appkey": ANDROID_HD_APP_KEY,
        "build": "2001100",
        "c_locale": "zh_CN",
        "channel": "master",
        "disable_rcmd": "0",
        "mobi_app": "android_hd",
        "platform": "android",
        "s_locale": "zh_CN",
        "statistics": "{\"appId\":5,\"platform\":3,\"version\":\"2.0.1\",\"abtest\":\"\"}",
        "ts": String(timestampSeconds)
    ]
}

private func androidLoginDeviceParams(buvid: String, deviceId: String, encryptedDeviceToken: String) -> [String: String] {
    return [
        "bili_local_id": deviceId,
        "buvid": buvid,
        "device": "phone",
        "device_id": deviceId,
        "device_name": "vivo",
        "device_platform": "Android14vivo",
        "dt": percentEncodeAppParam(encryptedDeviceToken),
        "local_id": buvid
    ]
}

private func putIfNotBlank(_ map: inout [String: String], _ key: String, _ value: String?) {
    if let value = value, !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { map[key] = value }
}

enum LoginAppAuthPolicy {
    static func buildAndroidSmsSendParams(phone: String, countryCode: Int, token: String?, challenge: String?, validate: String?, seccode: String?, buvid: String, loginSessionId: String, timestampSeconds: Int64) -> [String: String] {
        var params = androidLoginBaseParams(timestampSeconds: timestampSeconds)
        params["buvid"] = buvid
        params["local_id"] = buvid
        params["login_session_id"] = loginSessionId
        params["cid"] = String(countryCode)
        params["tel"] = phone
        putIfNotBlank(&params, "recaptcha_token", token)
        putIfNotBlank(&params, "gee_challenge", challenge)
        putIfNotBlank(&params, "gee_validate", validate)
        putIfNotBlank(&params, "gee_seccode", seccode)
        return params
    }

    static func buildAndroidSmsLoginParams(phone: String, countryCode: Int, code: Int, captchaKey: String, buvid: String, deviceId: String, encryptedDeviceToken: String, timestampSeconds: Int64) -> [String: String] {
        var params = androidLoginBaseParams(timestampSeconds: timestampSeconds)
        params.merge(androidLoginDeviceParams(buvid: buvid, deviceId: deviceId, encryptedDeviceToken: encryptedDeviceToken)) { _, new in new }
        params["cid"] = String(countryCode)
        params["tel"] = phone
        params["code"] = String(code)
        params["captcha_key"] = captchaKey
        params["from_pv"] = "main.my-information.my-login.0.click"
        params["from_url"] = percentEncodeAppParam("bilibili://user_center/mine")
        return params
    }

    static func buildAndroidPasswordLoginParams(username: String, encryptedPassword: String, token: String?, challenge: String?, validate: String?, seccode: String?, buvid: String, deviceId: String, encryptedDeviceToken: String, timestampSeconds: Int64) -> [String: String] {
        var params = androidLoginBaseParams(timestampSeconds: timestampSeconds)
        params.merge(androidLoginDeviceParams(buvid: buvid, deviceId: deviceId, encryptedDeviceToken: encryptedDeviceToken)) { _, new in new }
        params["username"] = username
        params["password"] = encryptedPassword
        params["permission"] = "ALL"
        putIfNotBlank(&params, "recaptcha_token", token)
        putIfNotBlank(&params, "gee_challenge", challenge)
        putIfNotBlank(&params, "gee_validate", validate)
        putIfNotBlank(&params, "gee_seccode", seccode)
        params["from_pv"] = "main.homepage.avatar-nologin.all.click"
        params["from_url"] = percentEncodeAppParam("bilibili://pegasus/promo")
        return params
    }
}