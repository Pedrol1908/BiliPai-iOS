import Foundation

/// 上游 profile/ProfileSkinVideoView.kt 的 Swift 对照：个人页皮肤视频 TextureView 裁剪（非不透明/不可聚焦/不可点击，按视频与视口宽高比裁剪而非放大视图）。
struct ProfileSkinVideoCropSpec: Equatable {
    var scaleX: Float = 1
    var scaleY: Float = 1
    var isOpaque: Bool = false
    var isFocusable: Bool = false
    var isClickable: Bool = false
    var importantForAccessibility: Bool = false
}

func resolveProfileSkinVideoCropScale(viewWidth: Int, viewHeight: Int, videoWidth: Int, videoHeight: Int, pixelRatio: Float = 1) -> (scaleX: Float, scaleY: Float) {
    guard viewWidth > 0, viewHeight > 0, videoWidth > 0, videoHeight > 0, pixelRatio > 0 else { return (1, 1) }
    let videoAspect = Float(videoWidth) * pixelRatio / Float(videoHeight)
    let viewportAspect = Float(viewWidth) / Float(viewHeight)
    // 与 PlayerView ZOOM 相反：保持视图尺寸不变，对纹理坐标做居中裁剪。
    if videoAspect > viewportAspect {
        let sx = viewportAspect / videoAspect
        return (sx, 1)
    } else {
        let sy = videoAspect / viewportAspect
        return (1, sy)
    }
}

func resolveProfileSkinVideoCropSpec() -> ProfileSkinVideoCropSpec { ProfileSkinVideoCropSpec() }

func shouldProfileSkinVideoViewConsumeTouch() -> Bool { false }