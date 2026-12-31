# 吃掉蛋糕地球 全屏套壳（iOS 源码）

和那个 APK 一样的原理：一个全屏 WKWebView，横屏锁定、隐藏状态栏和 Home 指示条，打开 patch.gg 的 Eat the Earth 页面。游戏本体不在 App 里，联网加载网页。

## 怎么变成 IPA

这份是源码，需要在一台 Mac 上用 Xcode 编译（仔仔的 Linux 机器编不了 iOS 程序）：

1. 在 Mac 上打开 Xcode，新建 iOS App 工程（Interface 选 Storyboard 或 SwiftUI 均可，语言 Swift）。
2. 把 `CakeFullscreen/` 里的 `AppDelegate.swift`、`ViewController.swift` 拖进工程，替换默认文件；如果工程带 SceneDelegate，删掉它，并在 Info.plist 里删掉 Application Scene Manifest 一项。
3. 用本目录的 `Info.plist` 内容合并到工程的 Info.plist（横屏、全屏、隐藏状态栏那几项是关键）。
4. Bundle Identifier 改成你自己的，比如 `com.你的名字.cake`。
5. Product → Archive，导出未签名/开发签名的 IPA；或者直接连手机 Run 到自己手机上。
6. 导出的 IPA 再用全能签签名安装。

## 说明

- patch.gg 页面本身打不开时，这个 App 打开也会是黑的，它只解决全屏，不解决服务器问题。
- 想换成打开别的游戏页，改 `ViewController.swift` 里的 `startURL` 一行就行。
