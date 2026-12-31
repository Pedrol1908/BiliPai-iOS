import SwiftUI

/// 外观配方预览与应用弹窗（对齐上游 AppearanceRecipeDialog 的当前/预览切换与应用流程）
struct AppearanceRecipePreviewSheet: View {
    let recipe: AppearanceRecipe
    @ObservedObject var settings: AppearanceSettings
    let onApply: (AppearanceSnapshot?) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var previewEnabled = true

    private var accent: Color { recipe.useRoseAccent ? BiliPalette.rose : BiliPalette.sky }

    private var previewScheme: ColorScheme? {
        if previewEnabled {
            switch recipe.themeMode {
            case "light": return .light
            case "dark": return .dark
            default: return nil
            }
        }
        return settings.preferredColorScheme()
    }

    private var themeText: String {
        switch recipe.themeMode {
        case "light": return "浅色"
        case "dark": return "深色"
        default: return "跟随系统"
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Picker("预览模式", selection: $previewEnabled) {
                        Text("当前外观").tag(false)
                        Text("配方预览").tag(true)
                    }
                    .pickerStyle(.segmented)
                    previewCard
                    VStack(alignment: .leading, spacing: 8) {
                        effectRow("主色", recipe.useRoseAccent ? "B 站粉" : "天空蓝")
                        effectRow("主题模式", themeText)
                        effectRow("液态玻璃 / 毛玻璃", recipe.glassEnabled ? "开启" : "关闭")
                        effectRow("夜间护眼", recipe.eyeProtection ? "开启 \(Int(recipe.eyeWarmth * 100))%" : "关闭")
                        effectRow("定时深色", recipe.darkScheduleEnabled ? "开启" : "关闭")
                    }
                    .padding(14)
                    .glassSurface(radius: 16)
                }
                .padding(16)
            }
            .navigationTitle(recipe.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("应用") {
                        let snapshot = settings.applyRecipe(recipe)
                        onApply(snapshot)
                        dismiss()
                    }
                    .bold()
                }
            }
        }
        .presentationDetents([.medium, .large])
        .preferredColorScheme(previewScheme)
    }

    private var previewCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                RoundedRectangle(cornerRadius: 10)
                    .fill(accent.gradient)
                    .frame(width: 56, height: 56)
                    .overlay(Image(systemName: recipe.icon).foregroundStyle(.white))
                VStack(alignment: .leading, spacing: 4) {
                    Text(previewEnabled ? recipe.title : "当前外观").font(.headline)
                    Text(previewEnabled ? recipe.summary : "应用配方前的外观状态")
                        .font(.caption2).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 8)
                        .fill(index == 0 ? accent.opacity(0.35) : Color(.secondarySystemBackground))
                        .frame(height: 54)
                }
            }
            HStack(spacing: 8) {
                Image(systemName: "play.fill").foregroundStyle(accent)
                Text("示例视频标题").font(.subheadline.weight(.semibold))
                Spacer(minLength: 0)
                Image(systemName: "heart").foregroundStyle(accent)
            }
            if previewEnabled && recipe.eyeProtection {
                Text("夜间护眼暖色滤镜").font(.caption2).foregroundStyle(.orange)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            if previewEnabled && recipe.glassEnabled {
                RoundedRectangle(cornerRadius: 18).fill(.ultraThinMaterial)
            } else {
                RoundedRectangle(cornerRadius: 18).fill(Color(.systemBackground))
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .fill(previewEnabled && recipe.eyeProtection ? Color.orange.opacity(recipe.eyeWarmth * 0.18) : Color.clear)
        )
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(accent.opacity(0.25), lineWidth: 1))
        .shadow(color: .black.opacity(0.08), radius: 12, y: 4)
    }

    private func effectRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Spacer()
            Text(value).font(.caption.weight(.semibold))
        }
    }
}
