# 片刻：用 TestFlight 装到 iPhone

这是一个最小的 SwiftUI 示例：一个离线专注计时，和一张只存在本机的清单。主屏幕名字是「片刻」。

签名和上传只能在你自己的 Mac 上做。当前仓库的构建环境是 Linux，没有 Xcode，也没有你的 Apple 开发者证书，所以包没法从这里直接传上 TestFlight。

## 你需要准备

- 一台 Mac，安装 Xcode 16 或更新版本
- 加入 [Apple Developer Program](https://developer.apple.com/programs/)（个人账号每年 99 美元）。免费 Apple ID 不能使用 TestFlight
- iPhone 系统为 iOS 17 或更高，并安装苹果官方的 TestFlight

## 1. 打开工程

双击打开：

`ios/SequoiaSample/SequoiaSample.xcodeproj`

## 2. 填上你的签名

选中左侧工程里的 SequoiaSample target，打开 **Signing & Capabilities**：

1. 勾选 **Automatically manage signing**
2. **Team** 选你的开发者团队
3. **Bundle Identifier** 改成你自己的，例如 `com.你的名字.moment`

Bundle ID 在全球范围只能属于一个开发者账号。默认值 `com.sequoiax.moment` 如果注册失败，就换成上面这种你自己的名字。后面在 App Store Connect 里要选同一个 ID。

## 3. 在 App Store Connect 新建 App

打开 [App Store Connect](https://appstoreconnect.apple.com)：

1. **证书、标识符和描述文件**里如果还没有这个 Bundle ID，先注册一个 App ID（Xcode 自动签名有时会替你注册）
2. **我的 App** → **+** → **新建 App**
   - 平台：iOS
   - 名称：片刻。这个名字如果已被占用，商店名称可以换一个，不影响手机桌面上的「片刻」
   - 主要语言：简体中文
   - 套装 ID：上一步那个 Bundle ID
   - SKU：`moment-sample`（只给你自己看，任意不重复的字符串即可）

## 4. 归档并上传

1. Xcode 顶部的运行设备改成 **Any iOS Device (arm64)**。选着模拟器时，Archive 是灰的
2. 菜单 **Product → Archive**
3. 弹出的 Organizer 里选中刚生成的归档，点 **Distribute App**
4. 选 **App Store Connect** → **Upload**
5. 签名保持自动，符号文件保持上传，一路下一步直到上传完成

## 5. 在手机上安装

1. App Store Connect 打开这个 App 的 **TestFlight** 页
2. 等构建从 Processing 变成可以测试。常见是几分钟到几十分钟
3. 工程已经声明不使用非豁免加密（`ITSAppUsesNonExemptEncryption = NO`），一般不会再问出口合规。如果仍出现 Missing Compliance，在该构建上回答「否」
4. **内部测试**：账号持有人自己就是内部测试员。用注册开发者时的同一个 Apple ID，在 iPhone 上打开 TestFlight，就能看到「片刻」
5. 点安装。装好后桌面图标是一棵树，名字是片刻

内部测试不需要苹果审核。外部测试（发给团队以外的人）才要先过 Beta 审核。

## 下次再传一版

TestFlight 拒绝同一个 Build 号。上传前在 target 的 **General → Identity** 里把 **Build** 从 1 改成 2。Version 保持 1.0 即可。

## 还没有付费开发者账号时

免费 Apple ID 不能上 TestFlight，但可以把 App 直接装到自己的手机上，大约 7 天后过期，也不能发给别人：

1. iPhone 用数据线连上 Mac，解锁并信任这台电脑
2. Xcode 顶部设备选你的 iPhone，Team 选 **Personal Team**
3. 按 Run
4. 若手机提示不受信任的开发者：设置 → 通用 → VPN 与设备管理 → 信任你的 Apple ID
