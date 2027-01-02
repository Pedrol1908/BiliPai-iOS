import Foundation

/// 上游 settings/webdav/WebDavBackupService.kt 的 Swift 对照：WebDAV 备份服务（XML 与 ZIP 内容类型；HTTP 超时连接 15s/读 20s/写 20s、失败重试、自定义 DNS 与协议、连接池登记；本地导出缺输出流报 w16a_wd_err_write_file 并按 buildWebDavBackupFileName 命名；本地校验缺输入流报 w16a_wd_err_read_file、可恢复项为 0 报 w16a_wd_err_not_bilipai、读流按 8192 缓冲累计超限报 w8s_cf_backup_too_large；本地恢复 restoredCount<=0 报 w16a_wd_err_scope_empty；测试连接与列出快照都先校验配置、Basic 认证、确保远端目录存在；backupNow 上传状态须为 200/201/204 否则 w16a_wd_err_upload_fmt，上传后若 maxRemoteBackups>0 尽力清理旧快照且单条失败忽略；restoreLatest 无快照报 w16a_wd_err_no_bak；restoreEntryInternal 下载非成功报 w16a_wd_err_dl_fmt、Content-Length 超上限报 w8s_cf_backup_too_large、恢复 0 项报 w16a_wd_err_empty_bak；deleteBackup 接受 200/202/204/404 否则 w16a_wd_err_del_fmt）。
let WEBDAV_XML_CONTENT_TYPE = "application/xml; charset=utf-8"
let WEBDAV_ZIP_CONTENT_TYPE = "application/zip"
let WEBDAV_CONNECT_TIMEOUT_SEC: Int64 = 15
let WEBDAV_READ_TIMEOUT_SEC: Int64 = 20
let WEBDAV_WRITE_TIMEOUT_SEC: Int64 = 20
let WEBDAV_READ_BUFFER_BYTES = 8192
let WEBDAV_UPLOAD_OK_CODES: [Int] = [200, 201, 204]
let WEBDAV_DELETE_OK_CODES: [Int] = [200, 202, 204, 404]
let WEBDAV_ERR_WRITE_FILE = "w16a_wd_err_write_file"
let WEBDAV_ERR_READ_FILE = "w16a_wd_err_read_file"
let WEBDAV_ERR_NOT_BILIPAI = "w16a_wd_err_not_bilipai"
let WEBDAV_ERR_SCOPE_EMPTY = "w16a_wd_err_scope_empty"
let WEBDAV_ERR_UPLOAD_FMT = "w16a_wd_err_upload_fmt"
let WEBDAV_ERR_NO_BAK = "w16a_wd_err_no_bak"
let WEBDAV_ERR_DL_FMT = "w16a_wd_err_dl_fmt"
let WEBDAV_ERR_TOO_LARGE = "w8s_cf_backup_too_large"
let WEBDAV_ERR_DEL_FMT = "w16a_wd_err_del_fmt"
let WEBDAV_ERR_EMPTY_BAK = "w16a_wd_err_empty_bak"

func shouldAcceptWebDavUploadCodeSpec(code: Int) -> Bool {
    WEBDAV_UPLOAD_OK_CODES.contains(code)
}

func shouldAcceptWebDavDeleteCodeSpec(code: Int) -> Bool {
    WEBDAV_DELETE_OK_CODES.contains(code)
}

func resolveWebDavInspectFailureSpec(restorableEntryCount: Int) -> String? {
    restorableEntryCount <= 0 ? WEBDAV_ERR_NOT_BILIPAI : nil
}

func resolveWebDavLocalRestoreFailureSpec(restoredCount: Int) -> String? {
    restoredCount <= 0 ? WEBDAV_ERR_SCOPE_EMPTY : nil
}

func resolveWebDavRemoteRestoreFailureSpec(restoredCount: Int) -> String? {
    restoredCount <= 0 ? WEBDAV_ERR_EMPTY_BAK : nil
}

func resolveWebDavRestoreLatestMissingSpec(hasLatest: Bool) -> String? {
    hasLatest ? nil : WEBDAV_ERR_NO_BAK
}

func resolveWebDavReadLimitExceededSpec(totalBytes: Int, maxBytes: Int) -> String? {
    totalBytes > maxBytes ? WEBDAV_ERR_TOO_LARGE : nil
}

func resolveWebDavContentLengthExceededSpec(contentLength: Int64, maxBytes: Int) -> String? {
    contentLength > Int64(maxBytes) ? WEBDAV_ERR_TOO_LARGE : nil
}

func shouldPruneWebDavAfterUploadSpec(maxRemoteBackups: Int) -> Bool {
    maxRemoteBackups > 0
}

func shouldIgnorePruneErrorSpec() -> Bool {
    true
}

func resolveWebDavBasicAuthSpec(username: String, password: String) -> String {
    let raw = "\(username):\(password)"
    return "Basic " + Data(raw.utf8).base64EncodedString()
}

func resolveWebDavBackupEntrySpec(fileName: String, sizeBytes: Int64, nowMs: Int64) -> (fileName: String, sizeBytes: Int64, lastModifiedEpochMs: Int64) {
    (fileName, sizeBytes, nowMs)
}

func resolveWebDavLocalExportDefaultScopesSpec(allScopes: [String]) -> [String] {
    allScopes
}

func resolveWebDavDownloadMethodSpec() -> String {
    "GET"
}

func resolveWebDavRequestHeadersSpec() -> [String] {
    ["Authorization"]
}

func shouldCancelWebDavWorkSpec(cancelled: Bool) -> Bool {
    cancelled
}