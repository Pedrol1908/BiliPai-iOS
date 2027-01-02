import Foundation

/// 上游 settings/screen/CommentFraudHistoryScreen.kt 的 Swift 对照：评论查重历史（7 种状态标签、bilibili:// 评论跳转 scheme 的 type=1 视频/其他详情两种生成规则与 anchor/root/secondary 参数）。
func commentFraudStatusLabelSpec(_ status: String) -> String {
    switch status {
    case "NORMAL": return "正常"
    case "SHADOW_BANNED": return "疑似 shadow ban"
    case "DELETED": return "已删除"
    case "INVISIBLE": return "不可见"
    case "UNDER_REVIEW": return "审核中"
    case "NOT_FOUND": return "未找到"
    default: return "未知"
    }
}

func generateBiliUrlSchemeSpec(type: Int, oid: Int64, root: Int64, rpid: Int64) -> String {
    let rootId: Int64 = root > 0 ? root : 0
    if type == 1 {
        if rootId > 0 {
            return "bilibili://video/\(oid)/?comment_root_id=\(rootId)&comment_secondary_id=\(rpid)"
        }
        return "bilibili://video/\(oid)/?comment_root_id=\(rpid)"
    }
    if rootId > 0 {
        return "bilibili://comment/detail/\(type)/\(oid)/\(rootId)?anchor=\(rpid)"
    }
    return "bilibili://comment/detail/\(type)/\(oid)/\(rpid)"
}