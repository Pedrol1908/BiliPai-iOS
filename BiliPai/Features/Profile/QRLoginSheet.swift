import SwiftUI
import CoreImage

struct QRLoginSheet: View {
    @ObservedObject var api: BiliAPI
    @ObservedObject var vault: CredentialVault
    let onClose: () -> Void

    @State private var qrImage: UIImage?
    @State private var qrKey = ""
    @State private var status = "正在生成二维码…"
    @State private var ticker: Timer?

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("扫码登录 BiliPai")
                    .font(.title3.weight(.bold))
                Text("使用 B 站 App 扫一扫，登录态仅保存在本机")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                ZStack {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(.white)
                    if let qrImage {
                        Image(uiImage: qrImage)
                            .interpolation(.none)
                            .resizable()
                            .scaledToFit()
                            .padding(18)
                    } else {
                        ProgressView().tint(BiliPalette.rose)
                    }
                }
                .frame(width: 260, height: 260)
                .shadow(color: .black.opacity(0.08), radius: 12)

                Label(status, systemImage: "qrcode.viewfinder")
                    .font(.subheadline)
                    .foregroundStyle(status.contains("成功") ? .green : .secondary)

                Button("刷新二维码") { Task { await generate() } }
                    .buttonStyle(.bordered)
                    .tint(BiliPalette.rose)

                Spacer()
            }
            .padding(24)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭", action: close)
                }
            }
        }
        .task { await generate() }
        .onDisappear { ticker?.invalidate() }
    }

    private func generate() async {
        ticker?.invalidate()
        status = "正在生成二维码…"
        qrImage = nil
        do {
            let result = try await api.qrGenerate()
            guard let url = result.url, let key = result.qrcodeKey else {
                status = "二维码生成失败，请重试"
                return
            }
            qrKey = key
            qrImage = Self.renderQR(url)
            status = "等待扫描"
            startPolling()
        } catch {
            status = error.localizedDescription
        }
    }

    private func startPolling() {
        ticker?.invalidate()
        ticker = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { _ in
            let key = self.qrKey
            guard !key.isEmpty else { return }
            Task { @MainActor in
                do {
                    let res = try await self.api.qrPoll(key: key)
                    switch res.code?.value ?? -1 {
                    case 0:
                        self.status = "登录成功"
                        self.ticker?.invalidate()
                        try? await Task.sleep(nanoseconds: 400_000_000)
                        self.onClose()
                    case 86038:
                        self.status = "二维码已过期，正在刷新"
                        await self.generate()
                    case 86090:
                        self.status = "已扫描，请在手机上确认"
                    default:
                        self.status = "等待扫描"
                    }
                } catch {
                    self.status = "轮询失败：\(error.localizedDescription)"
                }
            }
        }
    }

    private func close() {
        ticker?.invalidate()
        onClose()
    }

    private static func renderQR(_ text: String) -> UIImage? {
        guard let data = text.data(using: .utf8) else { return nil }
        let filter = CIFilter(name: "CIQRCodeGenerator")
        filter?.setValue(data, forKey: "inputMessage")
        filter?.setValue("Q", forKey: "inputCorrectionLevel")
        guard let output = filter?.outputImage else { return nil }
        let scaled = output.transformed(by: CGAffineTransform(scaleX: 8, y: 8))
        return UIImage(ciImage: scaled)
    }
}