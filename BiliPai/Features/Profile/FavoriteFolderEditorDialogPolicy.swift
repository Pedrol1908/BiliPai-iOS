import Foundation

/// 上游 list/FavoriteFolderEditorDialog.kt 的 Swift 对照：收藏夹编辑弹层（表单初值取自 folder：标题/简介/私有 attrs 判定，按 folder.id+账号身份记忆；保存中清焦点、禁用所有输入与返回/点外关闭，按钮文案切 w13_saving；表单最大高 0.55 屏高可滚动、项间距 Medium；字段：名称（w13_name / 占位 w13_folder_name_hint）、封面（w13_cover，有封面时按 FAVORITE_COVER_ASPECT_RATIO 裁剪圆角，选择文字 w13_pick_cover_gallery，存在已选图时显示调整 w13_cover_adjust）、简介（w13_intro / 占位 w13_optional，2~4 行）、私有开关（文案 w13_private_folder / w13_public_folder 随值切换）；确认按钮仅非保存中且标题去空白非空才可用，回调 onSave(标题, 简介, 私有, 封面 URI?)；取消按钮保存中禁用；裁剪源变更后弹裁剪弹层，解码限长边 2560px、失败提示 release648_cover_read_error，裁剪中禁止关闭，完成后写回封面 URI）。
let FAVORITE_EDITOR_MAX_HEIGHT_FRACTION: Float = 0.55
let FAVORITE_EDITOR_COVER_MAX_DECODE_PX = 2560
let FAVORITE_EDITOR_INTRO_MIN_LINES = 2
let FAVORITE_EDITOR_INTRO_MAX_LINES = 4
let FAVORITE_EDITOR_TITLE_RESOURCE = "w13_edit_info"
let FAVORITE_EDITOR_NAME_RESOURCE = "w13_name"
let FAVORITE_EDITOR_NAME_HINT_RESOURCE = "w13_folder_name_hint"
let FAVORITE_EDITOR_COVER_RESOURCE = "w13_cover"
let FAVORITE_EDITOR_COVER_CD_RESOURCE = "w13_folder_cover_cd"
let FAVORITE_EDITOR_PICK_COVER_RESOURCE = "w13_pick_cover_gallery"
let FAVORITE_EDITOR_ADJUST_COVER_RESOURCE = "release648_cover_adjust"
let FAVORITE_EDITOR_INTRO_RESOURCE = "w13_intro"
let FAVORITE_EDITOR_OPTIONAL_RESOURCE = "w13_optional"
let FAVORITE_EDITOR_PRIVATE_RESOURCE = "w13_private_folder"
let FAVORITE_EDITOR_PUBLIC_RESOURCE = "w13_public_folder"
let FAVORITE_EDITOR_SAVE_RESOURCE = "w13_save"
let FAVORITE_EDITOR_SAVING_RESOURCE = "w13_saving"
let FAVORITE_EDITOR_CANCEL_RESOURCE = "w13_cancel"
let FAVORITE_EDITOR_CROP_READ_ERROR_RESOURCE = "release648_cover_read_error"

struct FavoriteFolderDraftSpec: Equatable {
    var title: String = ""
    var intro: String = ""
    var isPrivate: Bool = false
    var sourceCoverUri: String? = nil
    var coverUri: String? = nil
    var pendingCropUri: String? = nil
}

func resolveFavoriteEditorMaxHeightDpSpec(screenHeightDp: Float) -> Float {
    screenHeightDp * FAVORITE_EDITOR_MAX_HEIGHT_FRACTION
}

func shouldClearFocusOnSavingSpec(isSaving: Bool) -> Bool {
    isSaving
}

func shouldAllowFavoriteEditorDismissSpec(isSaving: Bool) -> Bool {
    !isSaving
}

func shouldAllowFavoriteEditorFieldFocusSpec(isSaving: Bool) -> Bool {
    !isSaving
}

func shouldAcceptFavoriteCoverPickSpec(isSaving: Bool, uriSelected: Bool) -> Bool {
    !isSaving && uriSelected
}

func resolveFavoriteCoverSourceSpec(newCoverUri: String?, folderCover: String) -> String {
    guard let newUri = newCoverUri, !newUri.isEmpty else { return folderCover }
    return newUri
}

func shouldShowFavoriteCoverAdjustSpec(sourceCoverUri: String?) -> Bool {
    sourceCoverUri != nil
}

func resolveFavoritePrivacyLabelResourceSpec(isPrivate: Bool) -> String {
    isPrivate ? FAVORITE_EDITOR_PRIVATE_RESOURCE : FAVORITE_EDITOR_PUBLIC_RESOURCE
}

func canConfirmFavoriteFolderSaveSpec(isSaving: Bool, title: String) -> Bool {
    !isSaving && !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func resolveFavoriteSaveLabelResourceSpec(isSaving: Bool) -> String {
    isSaving ? FAVORITE_EDITOR_SAVING_RESOURCE : FAVORITE_EDITOR_SAVE_RESOURCE
}

func shouldAllowFavoriteEditorCancelSpec(isSaving: Bool) -> Bool {
    !isSaving
}

func resolveFavoriteCoverAcceptOrderSpec() -> [String] {
    ["setCoverUri", "clearPendingCrop"]
}

func shouldAllowFavoriteCropDismissSpec(isCropping: Bool) -> Bool {
    !isCropping
}

func resolveFavoriteCoverDecodeLimitPxSpec() -> Int {
    FAVORITE_EDITOR_COVER_MAX_DECODE_PX
}

func resolveFavoriteEditorSavePayloadSpec(draft: FavoriteFolderDraftSpec) -> (title: String, intro: String, isPrivate: Bool, coverUri: String?) {
    (draft.title, draft.intro, draft.isPrivate, draft.coverUri)
}

func resolveFavoriteEditorInitialDraftSpec(folderTitle: String, folderIntro: String, isPrivate: Bool) -> FavoriteFolderDraftSpec {
    FavoriteFolderDraftSpec(title: folderTitle, intro: folderIntro, isPrivate: isPrivate)
}

func shouldResetFavoriteEditorFieldsOnKeyChangeSpec(folderChanged: Bool, accountChanged: Bool) -> Bool {
    folderChanged || accountChanged
}