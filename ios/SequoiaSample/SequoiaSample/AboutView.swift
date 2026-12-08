import SwiftUI

struct AboutView: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        ZStack {
            Grove.paper(scheme).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 22) {
                HStack(spacing: 16) {
                    Image(systemName: "tree")
                        .font(.system(size: 28, weight: .medium))
                        .foregroundStyle(Grove.cream)
                        .frame(width: 64, height: 64)
                        .background(Grove.deep, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    VStack(alignment: .leading, spacing: 4) {
                        Text("片刻")
                            .font(.title.weight(.semibold))
                            .foregroundStyle(Grove.label(scheme))
                        Text(versionText)
                            .font(.subheadline)
                            .foregroundStyle(Grove.label(scheme).opacity(0.55))
                    }
                }

                Text("这是 Sequoia 仓库里的一个最小 iOS 示例，用来确认你能通过 TestFlight 装上并打开。上面有一个离线计时器，和一张存在本机的清单。")
                    .font(.body)
                    .foregroundStyle(Grove.label(scheme).opacity(0.86))
                    .fixedSize(horizontal: false, vertical: true)

                VStack(alignment: .leading, spacing: 10) {
                    fact("没有账号，也不会发起网络请求。")
                    fact("计时和勾选只写在这台手机的 UserDefaults 里。")
                    fact("要换一版，在 Xcode 里把 Build 加 1 再上传。")
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Grove.card(scheme), in: RoundedRectangle(cornerRadius: 24, style: .continuous))

                Spacer()
            }
            .padding(24)
        }
    }

    private var versionText: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "版本 \(version)（\(build)）"
    }

    private func fact(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Circle()
                .fill(Grove.leaf)
                .frame(width: 7, height: 7)
                .padding(.top, 7)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(Grove.label(scheme).opacity(0.82))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

#Preview {
    AboutView()
}
