import SwiftUI

struct SettingsView: View {
    @AppStorage("base") private var base = ""
    @AppStorage("token") private var token = ""

    @State private var draftBase = ""
    @State private var draftToken = ""
    @State private var status: String?
    @State private var ok = false
    @State private var testing = false

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.bg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        card("连接电脑") {
                            field("电脑地址", text: $draftBase,
                                  hint: "http://[2408:xxxx:xxxx::1]:8788")
                            field("口令", text: $draftToken,
                                  hint: "6 位数字，设置页里能看到")
                            HStack(spacing: 10) {
                                Button {
                                    Task { await test() }
                                } label: {
                                    HStack(spacing: 6) {
                                        if testing { ProgressView().tint(.black) }
                                        Text(testing ? "连接中…" : "测试连接")
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 11)
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(Theme.green)
                                .foregroundStyle(.black)
                                .disabled(testing)

                                Button("保存") { save() }
                                    .frame(width: 84)
                                    .padding(.vertical, 11)
                                    .background(RoundedRectangle(cornerRadius: 11).fill(Theme.card))
                                    .overlay(RoundedRectangle(cornerRadius: 11).stroke(Theme.line))
                                    .foregroundStyle(Theme.text)
                            }
                            if let status {
                                Text(status)
                                    .font(.footnote)
                                    .foregroundStyle(ok ? Theme.green : Color(red: 1, green: 0.35, blue: 0.32))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }

                        card("怎么拿到地址") {
                            Text("在电脑上打开小助手 → 侧栏「设置」→ 手机遥控，那里有二维码和带口令的完整地址。扫描或复制到上面即可。")
                                .font(.footnote).foregroundStyle(Theme.dim)
                            Text("同一个 Wi-Fi 用局域网地址；在外面用流量就用带 [ ] 的 IPv6 地址。")
                                .font(.footnote).foregroundStyle(Theme.dim)
                        }

                        card("关于") {
                            Text("小助手 iOS 版 1.0")
                                .font(.footnote).foregroundStyle(Theme.dim)
                            Text("服务仍然跑在你自己的电脑上，这个 App 只是遥控器，关了电脑就用不了。")
                                .font(.footnote).foregroundStyle(Theme.dim)
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear {
            draftBase = base
            draftToken = token
        }
    }

    private func save() {
        base = draftBase.trimmingCharacters(in: .whitespacesAndNewlines)
        token = draftToken.trimmingCharacters(in: .whitespacesAndNewlines)
        status = "已保存"
        ok = true
    }

    private func test() async {
        testing = true
        status = nil
        defer { testing = false }
        let b = draftBase.trimmingCharacters(in: .whitespacesAndNewlines)
        let t = draftToken.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !b.isEmpty else { status = "先填地址"; ok = false; return }
        do {
            let h = try await Api.get(Health.self, base: b, path: "/health", token: t)
            status = "连上了：\(h.app ?? "小助手")"
            ok = h.ok
            if h.ok { base = b; token = t }
        } catch {
            status = "连不上：" + error.localizedDescription
            ok = false
        }
    }

    private func card<C: View>(_ title: String, @ViewBuilder content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(Theme.text)
            content()
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.card))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.line, lineWidth: 1))
    }

    private func field(_ label: String, text: Binding<String>, hint: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.caption).foregroundStyle(Theme.dim)
            TextField(hint, text: text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .keyboardType(.URL)
                .font(.system(.footnote, design: .monospaced))
                .padding(.horizontal, 12).padding(.vertical, 10)
                .background(RoundedRectangle(cornerRadius: 10).fill(Color.black.opacity(0.35)))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.line, lineWidth: 1))
                .foregroundStyle(Theme.text)
        }
    }
}
