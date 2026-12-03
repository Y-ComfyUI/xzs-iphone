# 小助手 iOS 版

原生 SwiftUI 客户端，连着你自己电脑上的小助手服务（默认 8788 端口）。目前三块：

- **片库**：读出电脑上可播放的片子，原生列表 + 原生播放器（支持拖动进度）
- **指挥电脑**：聊天式指令面板，几个常用指令做成一键按钮
- **设置**：填电脑地址和口令，测试连接、保存

服务端仍在电脑上跑，App 只是遥控器。

## 下载 ipa（不用登录 GitHub）

每次编译成功后，ipa 会自动放进仓库的 `dist/` 目录，直链：

```
https://raw.githubusercontent.com/Y-ComfyUI/xzs-iphone/main/dist/XZS.ipa
```

首次构建还没跑完时这个链接会是 404，等 Actions 变绿再点。

## 怎么装到 iPhone

用爱思助手签名安装（未签名 ipa 不能直接装）：

1. 电脑装爱思助手，手机用数据线连电脑
2. 爱思助手 → **工具箱 → IPA 签名**，选下载下来的 `XZS.ipa`
3. 用你的 Apple ID 签名，签完点安装到手机
4. 手机上「设置 → 通用 → VPN与设备管理」信任一下描述文件

免费 Apple ID 签的包 **7 天失效**，到期用同样的步骤重签一次即可，App 里的数据不会丢（地址和口令存在手机上）。

## 构建

本仓库自带 GitHub Actions 工作流 `.github/workflows/build-ipa.yml`：推代码到 `main` 就自动在 GitHub 的 macOS 机器上编译出一个**未签名**的 `XZS.ipa`，并自动提交到 `dist/XZS.ipa`。

## 本地改代码

工程用 XcodeGen 生成：`xcodegen generate` 之后打开 `XZS.xcodeproj`。

- 部署目标 iOS 16，只支持 iPhone 竖屏 + 播放时横屏
- 因为走的是 `http://` 的 IPv6 地址，`Info.plist` 里开了 ATS 例外，并声明了本地网络用途
