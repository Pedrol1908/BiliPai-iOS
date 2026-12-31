import Foundation

/// 上游动态卡片模块的最小数据模型（DynamicItem / module_author / module_stat / module_fold / module_tag / module_dispute / module_more）。
struct DynamicAuthorModule: Equatable {
    var mid: Int64?
    var pub_ts: Int64?
}

struct DynamicLikeStat: Equatable {
    var count: Int = 0
    var status: Bool = false
}

struct DynamicForwardStat: Equatable {
    var count: Int = 0
    var status: Bool = false
}

struct DynamicStatModule: Equatable {
    var forward: DynamicForwardStat = DynamicForwardStat()
    var like: DynamicLikeStat = DynamicLikeStat()
}

struct DynamicFoldModule: Equatable {
    var statement: String = ""
    var ids: [String] = []
}

struct DynamicTagModule: Equatable {
    var text: String = ""
}

struct DynamicDisputeModule: Equatable {
    var title: String = ""
    var desc: String = ""
}

struct DynamicThreePointParams: Equatable {
    var dyn_id_str: String?
    var dyn_type: Int?
    var rid_str: String?
}

struct DynamicModal: Equatable {
    var title: String?
    var content: String?
    var confirm: String?
    var cancel: String?
}

struct DynamicThreePointItem: Equatable {
    var type: String = ""
    var label: String = ""
    var params: DynamicThreePointParams?
    var modal: DynamicModal?
}

struct DynamicMoreModule: Equatable {
    var three_point_items: [DynamicThreePointItem] = []
}

struct DynamicModules: Equatable {
    var module_author: DynamicAuthorModule?
    var module_stat: DynamicStatModule?
    var module_fold: DynamicFoldModule?
    var module_tag: DynamicTagModule?
    var module_dispute: DynamicDisputeModule?
    var module_more: DynamicMoreModule?
}

struct DynamicItem: Equatable, Identifiable {
    let id_str: String
    var type: Int = 0
    var visible: Bool = true
    var modules: DynamicModules = DynamicModules()
    var id: String { id_str }
}