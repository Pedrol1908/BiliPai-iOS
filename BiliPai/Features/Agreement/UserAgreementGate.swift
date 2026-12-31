import SwiftUI

/// 上游 UserAgreementGate.kt 的 SwiftUI 对照。
/// 首次启动或协议版本升级时展示；必须滚动阅读至末尾后才能同意，拒绝后不进入主界面。
struct UserAgreementGate<Content: View>: View {
    @ViewBuilder private let content: () -> Content
    @StateObject private var store = UserAgreementStore.shared
    @State private var crashTrackingEnabled = false
    @State private var analyticsEnabled = false
    @State private var didLoadChoice = false
    @State private var hasReadToEnd = false
    @State private var declined = false
    @State private var showDeclineConfirm = false

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        Group {
            if store.isAccepted {
                content()
            } else if declined {
                declinedView
            } else {
                agreementScreen
            }
        }
        .onAppear { loadInitialChoiceIfNeeded() }
    }

    private var agreementScreen: some View {
        VStack(spacing: 0) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(UserAgreementText.title)
                            .font(.title2.weight(.bold))
                        Text(store.hasPreviousAgreement ? "协议已更新（当前版本 v\(UserAgreementText.version)），请阅读并重新确认。" : "首次使用前，请完整阅读并同意以下协议。")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    ForEach(UserAgreementText.sections) { section in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 8) {
                                Text(section.title).font(.headline)
                                if store.isNewSection(section) {
                                    Text("本次更新")
                                        .font(.caption2.weight(.semibold))
                                        .padding(.horizontal, 6).padding(.vertical, 2)
                                        .background(BiliPalette.rose.opacity(0.15), in: Capsule())
                                        .foregroundStyle(BiliPalette.rose)
                                }
                            }
                            ForEach(section.bodyLines, id: \.self) { line in
                                Text(line)
                                    .font(.footnote)
                                    .foregroundStyle(.primary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .glassSurface(radius: 16)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text(UserAgreementText.telemetrySectionTitle).font(.headline)
                        Text(UserAgreementText.telemetrySectionHint).font(.caption).foregroundStyle(.secondary)
                        Toggle(isOn: $crashTrackingEnabled) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(UserAgreementText.crashTrackingTitle).font(.subheadline)
                                Text(UserAgreementText.crashTrackingSubtitle).font(.caption2).foregroundStyle(.secondary)
                            }
                        }
                        Toggle(isOn: $analyticsEnabled) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(UserAgreementText.analyticsTitle).font(.subheadline)
                                Text(UserAgreementText.analyticsSubtitle).font(.caption2).foregroundStyle(.secondary)
                            }
                        }
                    }
                    .padding(14)
                    .glassSurface(radius: 16)

                    Text(UserAgreementText.readToEnd)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .onAppear { hasReadToEnd = true }
                }
                .padding(18)
            }

            VStack(spacing: 10) {
                if !hasReadToEnd {
                    Text(UserAgreementText.readToEndAction)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Button {
                    guard hasReadToEnd else { return }
                    withAnimation(.easeInOut(duration: 0.2)) {
                        _ = store.accept(choice: UserAgreementTelemetryChoice(crashTrackingEnabled: crashTrackingEnabled, analyticsEnabled: analyticsEnabled))
                    }
                } label: {
                    Text(UserAgreementText.agreeContinue)
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(BiliPalette.rose)
                .disabled(!hasReadToEnd)

                Button(role: .destructive) {
                    showDeclineConfirm = true
                } label: {
                    Text(UserAgreementText.declineExit)
                        .font(.subheadline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .padding(.bottom, 10)
            .background(.ultraThinMaterial)
        }
        .alert("退出应用？", isPresented: $showDeclineConfirm) {
            Button("继续阅读", role: .cancel) { }
            Button("不同意并退出", role: .destructive) { declined = true }
        } message: {
            Text("不同意协议将无法使用 BiliPai，应用不会读取或上传任何数据。")
        }
    }

    private var declinedView: some View {
        VStack(spacing: 16) {
            Image(systemName: "hand.raised.fill")
                .font(.system(size: 42))
                .foregroundStyle(BiliPalette.rose)
            Text("无法继续使用")
                .font(.title2.weight(.bold))
            Text("您已选择不同意《BiliPai 用户协议与隐私政策》。应用不会进入主界面，也不会收集或上传任何数据。")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("重新查看协议") {
                declined = false
                showDeclineConfirm = false
            }
            .buttonStyle(.borderedProminent)
            .tint(BiliPalette.rose)
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func loadInitialChoiceIfNeeded() {
        guard !didLoadChoice else { return }
        didLoadChoice = true
        let choice = UserAgreementTelemetryPolicy.initialChoice()
        crashTrackingEnabled = choice.crashTrackingEnabled
        analyticsEnabled = choice.analyticsEnabled
        hasReadToEnd = false
    }
}
