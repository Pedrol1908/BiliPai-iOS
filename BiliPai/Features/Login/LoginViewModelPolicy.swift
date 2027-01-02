import Foundation

/// 上游 login/LoginViewModel.kt 的 Swift 对照：登录 ViewModel（AndroidViewModel；状态密封类含 Loading、QrCode(bitmap)、Scanned(bitmap)、Success、HighQualityAuthorization、Error(msg)、PhoneIdle、CaptchaReady(captchaData)、SmsSent(captchaKey)、PasswordMode、RiskVerificationRequired(hideTel/message/errorMessage)、RiskCaptchaReady(hideTel/gt/challenge/recaptchaToken)、RiskSmsSent(hideTel/captchaKey/errorMessage)；默认状态 Loading；验证码请求状态 captchaRequest 可空；手机区号列表初始 resolveFallbackPhoneRegions；二维码轮询 isPolling 与 qrcodeKey；loadQrCode 默认走 TV 端登录以取得 access_token（支持 4K/HDR/1080P60 高画质），Web 二维码登录保留为备用；二维码用 zxing QRCodeWriter 生成位图（Dispatchers 后台）；状态更新与轮询取消注意 isPolling 门控；未登录/风险校验分流，手机号登录密码模式命中 status=2 时进入绑定手机短信验证；错误文案用 localizedString）。
enum LoginStateKindSpec: String {
    case loading = "Loading"
    case qrCode = "QrCode"
    case scanned = "Scanned"
    case success = "Success"
    case highQualityAuthorization = "HighQualityAuthorization"
    case error = "Error"
    case phoneIdle = "PhoneIdle"
    case captchaReady = "CaptchaReady"
    case smsSent = "SmsSent"
    case passwordMode = "PasswordMode"
    case riskVerificationRequired = "RiskVerificationRequired"
    case riskCaptchaReady = "RiskCaptchaReady"
    case riskSmsSent = "RiskSmsSent"
}

func resolveLoginInitialStateKindSpec() -> String {
    LoginStateKindSpec.loading.rawValue
}

func shouldUseTvQrLoginByDefaultSpec() -> Bool {
    true
}

func resolveLoginQrPayloadKeySpec(qrcodeKey: String) -> String {
    qrcodeKey
}

func shouldPollLoginQrSpec(isPolling: Bool) -> Bool {
    isPolling
}

func resolveLoginPollStateAfterScanSpec(current: String) -> String {
    current == "QRCODE" ? "SCANNED" : current
}

func shouldStopLoginPollingOnSuccessSpec(state: String) -> Bool {
    state == "SUCCESS" || state == "HIGH_QUALITY_AUTHORIZATION"
}

func resolveLoginPhoneRiskOutcomeSpec(statusCode: Int) -> String {
    statusCode == 2 ? "riskVerificationRequired" : "passwordLogin"
}

func resolveLoginCaptchaRequestKeySpec(captchaKey: String, tel: String) -> String {
    "\(tel):\(captchaKey)"
}

func shouldAllowLoginSmsSendSpec(phoneValid: Bool, captchaReady: Bool, isSending: Bool) -> Bool {
    phoneValid && captchaReady && !isSending
}

func resolveLoginFallbackPhoneRegionSpec() -> String {
    "86"
}

func shouldResetLoginStateOnErrorSpec(errorMessage: String) -> Bool {
    !errorMessage.trimmingCharacters(in: .whitespaces).isEmpty
}

func resolveLoginErrorTextSpec(serverMessage: String?, fallback: String) -> String {
    guard let m = serverMessage, !m.trimmingCharacters(in: .whitespaces).isEmpty else { return fallback }
    return m
}

func shouldUseHighQualityAuthorizationPathSpec(wantsAccessToken: Bool) -> Bool {
    wantsAccessToken
}

func resolveLoginQrBitmapSizePxSpec() -> Int {
    512
}

func shouldPersistLoginSessionOnSuccessSpec() -> Bool {
    true
}

func shouldClearCaptchaRequestAfterSendSpec(sent: Bool) -> Bool {
    sent
}

func resolveLoginPhoneRegionListDefaultSpec() -> [String] {
    ["86"]
}

func shouldSwitchToPasswordModeSpec(modeRequested: Bool) -> Bool {
    modeRequested
}

func shouldHandleLoginRiskSmsResendSpec(canResend: Bool) -> Bool {
    canResend
}
func shouldAbortLoginPollingOnErrorSpec(hasError: Bool) -> Bool {
    hasError
}
func shouldGenerateLoginQrOffMainThreadSpec() -> Bool {
    true
}
func shouldUpdateLoginQrBitmapOnScanSpec() -> Bool {
    true
}
func resolveLoginRetryDelayMsSpec() -> Int {
    1500
}
func shouldAllowLoginPhoneSubmitSpec(phoneNonEmpty: Bool, notSending: Bool) -> Bool {
    phoneNonEmpty && notSending
}
func shouldResetRiskStateOnNewAttemptSpec() -> Bool {
    true
}
func shouldShowLoginRiskCaptchaSpec(state: String) -> Bool {
    state == "RiskCaptchaReady"
}
func shouldUseLoginTvQrFallbackToWebSpec(tvFailed: Bool) -> Bool {
    tvFailed
}
func shouldStoreLoginCookiesOnSuccessSpec(success: Bool) -> Bool {
    success
}
func shouldCancelLoginJobsOnClearedSpec() -> Bool {
    true
}
func shouldShowLoginQrExpiredSpec(state: String) -> Bool {
    state == "QRCODE_EXPIRED"
}
func resolveLoginSmsSentKeySpec(captchaKey: String) -> String {
    captchaKey
}
func shouldKeepLoginPhoneRegionsFallbackSpec(regionsEmpty: Bool) -> Bool {
    regionsEmpty
}
func shouldUseLoginZxingEncoderSpec() -> Bool {
    true
}
func shouldVerifyLoginCaptchaBeforeSmsSpec() -> Bool {
    true
}
func shouldShowLoginPasswordModeSpec(mode: String) -> Bool {
    mode == "PasswordMode"
}
func shouldRestoreLoginStateAfterRecreateSpec() -> Bool {
    false
}
func shouldClearLoginErrorOnRetrySpec() -> Bool {
    true
}
func shouldUseLoginNetworkModuleApiSpec() -> Bool {
    true
}
func resolveLoginSuccessActionSpec() -> String {
    "Success"
}
func resolveLoginHighQualityAuthorizationActionSpec() -> String {
    "HighQualityAuthorization"
}
func shouldCompleteLoginAfterRiskVerificationSpec(verified: Bool) -> Bool {
    verified
}
func shouldShowLoginRiskVerificationSpec(state: String) -> Bool {
    state == "RiskVerificationRequired"
}
func shouldUseLoginAppContextSpec() -> Bool {
    true
}
func shouldTrackLoginPollCountSpec() -> Bool {
    true
}
func shouldHandleLoginPollNetworkErrorSpec(retryable: Bool) -> Bool {
    retryable
}
func shouldResetLoginOnCancelSpec() -> Bool {
    true
}
func shouldShowLoginQrLoadingSpec(state: String) -> Bool {
    state == "Loading"
}
func shouldSaveLoginAccountSessionSpec() -> Bool {
    true
}
func shouldShowLoginCaptchaReadySpec(captchaNonNil: Bool) -> Bool {
    captchaNonNil
}
func shouldTryLoginWithPasswordSpec(passwordNonEmpty: Bool) -> Bool {
    passwordNonEmpty
}
func shouldRefreshLoginQrSpec(keyExpired: Bool) -> Bool {
    keyExpired
}
func resolveLoginErrorStateKindSpec() -> String {
    "Error"
}
func shouldUseLoginLoggerSpec() -> Bool {
    true
}
func shouldShowLoginQrBitmapSpec(bitmapNonNil: Bool) -> Bool {
    bitmapNonNil
}