import SwiftUI

struct ConsoleView: View {
    @AppStorage("base") private var base = ""
    @AppStorage("token") private var token = ""

    struct Msg: Identifiable {
        let id = UUID()
        let text: String
        let mine: Bool
        let failed: Bool
    }

    @State private var msgs: [Msg] = [
        Msg(text: "发一句话，电脑就执行。比如「截图」「打开微信」「锁屏」。", mine: false, failed: false)
    ]
    @State private var input = ""
    @State private var busy = false
    @FocusState private var focused: Bool

    private let quick = ["截图", "帮助", "静音", "播放", "随机壁纸", "锁屏"]

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.bg.ignoresSafeArea()
                VStack(spacing: 0) {
                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(alignment: .leading, spacing: 10) {
                                ForEach(msgs) { m in bubble(m).id(m.id) }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                        }
                        .onChange(of: msgs.count) { _ in
                            if let last = msgs.last {
                                withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                            }
                        }
                    }
                    quickBar
                    inputBar
                }
            }
            .navigationTitle("指挥电脑")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func bubble(_ m: Msg) -> some View {
        HStack {
            if m.mine { Spacer(minLength: 40) }
            Text(m.text)
                .font(.subheadline)
                .foregroundStyle(m.mine ? Color.black.opacity(0.85) : Theme.text)
                .padding(.horizontal, 13).padding(.vertical, 9)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(m.mine ? Theme.green : Theme.card)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(m.failed ? Color.red.opacity(0.5) : Color.clear, lineWidth: 1)
                )
            if !m.mine { Spacer(minLength: 40) }
        }
    }

    private var quickBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(quick, id: \.self) { q in
                    Button(q) { send(q) }
                        .font(.footnote)
                        .padding(.horizontal, 12).padding(.vertical, 7)
                        .background(Capsule().fill(Theme.card))
                        .overlay(Capsule().stroke(Theme.line, lineWidth: 1))
                        .foregroundStyle(Theme.text)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
    }

    private var inputBar: some View {
        HStack(spacing: 10) {
            TextField("说一句话…", text: $input, axis: .vertical)
                .lineLimit(1...4)
                .focused($focused)
                .padding(.horizontal, 14).padding(.vertical, 10)
                .background(RoundedRectangle(cornerRadius: 14).fill(Theme.card))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.line, lineWidth: 1))
                .foregroundStyle(Theme.text)
                .submitLabel(.send)
                .onSubmit { send(input) }
            Button {
                send(input)
            } label: {
                Image(systemName: busy ? "hourglass" : "arrow.up")
                    .font(.system(size: 15, weight: .bold))
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(Theme.green))
                    .foregroundStyle(.black)
            }
            .disabled(busy || input.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .padding(.horizontal, 14)
        .padding(.top, 6)
        .padding(.bottom, 10)
        .background(Theme.bg)
    }

    private func send(_ raw: String) {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !busy else { return }
        input = ""
        focused = false
        msgs.append(Msg(text: text, mine: true, failed: false))
        busy = true
        Task {
            do {
                let r = try await Api.post(CmdResult.self, base: base, path: "/cmd",
                                           token: token, body: ["text": text])
                msgs.append(Msg(text: r.msg ?? (r.ok ? "已执行" : "没执行成功"),
                                mine: false, failed: !r.ok))
            } catch {
                msgs.append(Msg(text: error.localizedDescription, mine: false, failed: true))
            }
            busy = false
        }
    }
}
