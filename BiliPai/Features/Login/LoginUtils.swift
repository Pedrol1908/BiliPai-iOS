import Foundation

/// 上游 LoginUtils.kt 的 Swift 对照：Web 登录页注入样式。
enum LoginUtils {
    static let webLoginInjectJS = """
    javascript:(function() {
        setTimeout(function() {
            var style = document.createElement('style');
            style.innerHTML = `
                /* 只调整协议文字的位置，避免和按钮重叠 */
                .clause-tip, .clause-checkbox, .clause-wrapper,
                .protocol, .agreement-box, .user-agreement {
                    margin-top: 30px !important;
                    padding-top: 15px !important;
                }
                
                /* 确保登录按钮有足够的下边距 */
                .login-btn-wrap, .btn-login, .submit-btn {
                    margin-bottom: 25px !important;
                }
            `;
            document.head.appendChild(style);
        }, 500);
    })()
"""
}
