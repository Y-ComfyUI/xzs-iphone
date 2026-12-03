import SwiftUI
import AVKit

struct LibraryView: View {
    @AppStorage("base") private var base = ""
    @AppStorage("token") private var token = ""

    @State private var items: [MediaItem] = []
    @State private var loading = false
    @State private var error: String?
    @State private var playing: MediaItem?

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.bg.ignoresSafeArea()
                content
            }
            .navigationTitle("片库")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await load() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
        }
        .task { await load() }
        .refreshable { await load() }
        .sheet(item: $playing) { item in
            PlayerSheet(item: item, base: base, token: token)
        }
    }

    @ViewBuilder
    private var content: some View {
        if loading && items.isEmpty {
            ProgressView("正在读取电脑上的片库…").tint(Theme.green)
        } else if let error {
            VStack(spacing: 14) {
                Image(systemName: "wifi.exclamationmark")
                    .font(.system(size: 34)).foregroundStyle(Theme.dim)
                Text(error).multilineTextAlignment(.center)
                    .foregroundStyle(Theme.dim).padding(.horizontal, 32)
                Button("重试") { Task { await load() } }
                    .buttonStyle(.borderedProminent).tint(Theme.green)
            }
        } else if items.isEmpty {
            VStack(spacing: 10) {
                Image(systemName: "film").font(.system(size: 40)).foregroundStyle(Theme.dim)
                Text("片库是空的").foregroundStyle(Theme.dim)
                Text("电脑上下载或抓的片子会出现在这里").font(.footnote).foregroundStyle(Theme.dim)
            }
        } else {
            List {
                ForEach(items) { item in
                    Button {
                        playing = item
                    } label: {
                        HStack(spacing: 12) {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Theme.card)
                                .frame(width: 54, height: 54)
                                .overlay(Image(systemName: "play.fill")
                                    .foregroundStyle(Theme.green))
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.name)
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(Theme.text)
                                    .lineLimit(2)
                                Text("\(item.sizeText) · \(item.dateText)")
                                    .font(.caption).foregroundStyle(Theme.dim)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption).foregroundStyle(Theme.dim)
                        }
                        .padding(.vertical, 6)
                    }
                    .listRowBackground(Theme.card)
                }
            }
            .scrollContentBackground(.hidden)
        }
    }

    private func load() async {
        guard !base.trimmingCharacters(in: .whitespaces).isEmpty else {
            error = "还没填电脑地址，去「设置」里填一下"
            return
        }
        loading = true
        defer { loading = false }
        do {
            let r = try await Api.get(MediaList.self, base: base, path: "/list", token: token)
            items = r.items ?? []
            error = r.ok ? nil : (r.msg ?? "读取失败")
        } catch {
            self.error = error.localizedDescription
            items = []
        }
    }
}

struct PlayerSheet: View {
    let item: MediaItem
    let base: String
    let token: String

    @State private var player: AVPlayer?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if let player {
                VideoPlayer(player: player)
                    .ignoresSafeArea()
            } else {
                Text("地址无效").foregroundStyle(.white)
            }
        }
        .overlay(alignment: .topTrailing) {
            Button {
                player?.pause()
                dismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(.white.opacity(0.8))
                    .padding(14)
            }
        }
        .onAppear {
            if let u = try? Api.streamURL(base: base, name: item.name, token: token) {
                let p = AVPlayer(url: u)
                player = p
                p.play()
            }
        }
        .onDisappear { player?.pause() }
    }
}
