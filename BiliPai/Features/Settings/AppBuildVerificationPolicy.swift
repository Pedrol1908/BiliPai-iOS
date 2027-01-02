import Foundation

/// 上游 settings/update/AppBuildVerificationPolicy.kt 的 Swift 对照：构建校验状态（VERIFIED/LIKELY_VERIFIED/UNVERIFIED；commit/workflow/release tag/APK SHA-256、不可变发布与 attestation）。
enum AppBuildVerificationStatus: String, Equatable {
    case verified = "VERIFIED", likelyVerified = "LIKELY_VERIFIED", unverified = "UNVERIFIED"
}

struct AppBuildVerificationState: Equatable {
    var status: AppBuildVerificationStatus
    var summary: String
    var sourceCommitSha: String? = nil
    var workflowRunId: String? = nil
    var workflowRunUrl: String? = nil
    var releaseTag: String? = nil
    var localApkSha256: String? = nil
    var remoteApkSha256: String? = nil
    var releaseIsImmutable: Bool? = nil
    var hasAttestation: Bool = false
}

func resolveAppBuildVerificationState(currentVersion: String, localCommitSha: String, localWorkflowRunId: String, localReleaseTag: String, localApkSha256: String?, remoteCommitSha: String?, remoteApkSha256: String?, releaseImmutable: Bool?, hasAttestation: Bool) -> AppBuildVerificationState {
    let sha = localApkSha256?.lowercased() ?? ""
    let remoteSha = remoteApkSha256?.lowercased() ?? ""
    let commitMatch = !localCommitSha.isEmpty && localCommitSha == remoteCommitSha
    let shaMatch = !sha.isEmpty && sha == remoteSha
    let status: AppBuildVerificationStatus
    if commitMatch && shaMatch && (releaseImmutable ?? false) && hasAttestation { status = .verified }
    else if shaMatch || commitMatch { status = .likelyVerified }
    else { status = .unverified }
    let summary: String
    switch status {
    case .verified: summary = "构建已校验"
    case .likelyVerified: summary = "构建基本可信"
    case .unverified: summary = "无法校验构建来源"
    }
    return AppBuildVerificationState(status: status, summary: summary, sourceCommitSha: localCommitSha, workflowRunId: localWorkflowRunId, workflowRunUrl: nil, releaseTag: localReleaseTag, localApkSha256: sha, remoteApkSha256: remoteSha, releaseIsImmutable: releaseImmutable, hasAttestation: hasAttestation)
}

func shouldWarnOnUnverifiedAppBuild(_ state: AppBuildVerificationState) -> Bool { state.status == .unverified }