<h1 align="center">
  <img src="Resources/vid/ice-bar.gif" width="100%" alt="macOS 菜单栏管理工具 Ice，演示 Ice Bar 内的邮件角标更新、面板收起和重新展开">
</h1>

<p align="center">
  <a href="README.md">English</a> · <strong>简体中文</strong>
  &nbsp;&nbsp; / &nbsp;&nbsp;
  <a href="#安装">安装</a> · <a href="#设置-ice-bar">设置 Ice Bar</a> · <a href="#赞助">赞助</a>
</p>

**Ice** 帮你把 Mac 菜单栏留给常用图标。其他应用可以收进 **Ice Bar**，需要时点一下，就能在菜单栏下方找到它们。

这是 [dplei 维护的分支](https://github.com/dplei/Ice)，主要改进 Ice Bar 和 macOS 27 上的使用体验。[演示动图](script/README.md#render-the-readme-animation)由代码生成，使用示例图标和虚构的通知数据。

## 这个分支改了什么

- **隐藏后也能认出应用。** Ice Bar 优先显示应用原本的菜单栏图标。面板打开时，每两秒读取一次 Dock 角标，显示通知红点或未读数。
- **刷新时图标留在原位。** 重新扫描期间继续显示上一次的图标列表。点击图标时，Ice 设置窗口也不会再跳到前台。
- **系统菜单点一次就能打开。** 从 macOS 27.3.1 起，Wi-Fi、电池、控制中心和时钟的点击交给系统直接处理。详见[修复与验证记录](docs/ice-bar-macos-27.md)。

## 安装

Ice 的最低系统要求为 **macOS 14**。这个分支暂未发布安装包。仓库的构建脚本面向 **Apple 芯片 Mac**，需要安装 Xcode。

```sh
git clone https://github.com/dplei/Ice.git
cd Ice
./script/build.sh
```

打开 `release/Ice.dmg`，把 **Ice** 拖进「应用程序」。如果正在运行其他版本的 Ice，先退出再启动这个版本。每次构建都会清空并重建 `release/` 目录。

> [!IMPORTANT]
> **首次打开时可能被 Gatekeeper 拦截。** 发布版使用自签名证书，未经 Apple 公证。如果 macOS 提示无法验证开发者，请先确认应用由你自己构建，或来自 [dplei/Ice 发布页](https://github.com/dplei/Ice/releases)。尝试打开 Ice 后，进入「系统设置 → 隐私与安全性」，在 Ice 的提示旁点击「仍要打开」并确认。如果系统提示应用包含恶意软件或已损坏，请停止安装并核查下载文件。详见 [Apple 官方说明](https://support.apple.com/zh-cn/102445)。

### 更新

发布版通过 Sparkle 检查本分支的 GitHub Releases。Ice 会验证更新清单的签名，并在解压前验证安装包签名。自动检查开关位于 **Ice Settings → About**。

**从其他版本迁移时，请先手动安装一次这个分支。** 旧版本可能仍在检查上游更新。Debug 构建和未配置 Sparkle 公钥的本地构建不检查更新。从源码安装的用户可以运行 `git pull --ff-only`，重新构建并替换应用。

## 权限

在「系统设置 → 隐私与安全性」中授予 Ice **辅助功能**权限，用于识别和排列菜单栏图标。**屏幕录制**是可选权限，获取原生图标图像和调整菜单栏外观时会用到。使用本地签名的版本重新构建后，可能需要再次授权。

## 设置 Ice Bar

1. 右键点击菜单栏里的 Ice 图标（默认为圆点），选择 **Ice Settings…**。
2. 在 **General** 中开启 **Use Ice Bar**。想用动图里的方块图标，可以把 **Ice icon** 设为 **Ice Cube**。
3. 在 **Menu Bar Layout** 中，把图标从 **Visible** 拖到 **Hidden**。想给很少用的应用单独分组，可以在 **Advanced** 中开启 **Enable always-hidden section**。
4. 点击 Ice 图标展开面板。如果少了某个应用，点击刷新按钮。扫描时，隐藏的图标可能会短暂出现。

在 macOS 27 上，间距设置只影响第三方应用图标，系统图标的间距由 macOS 决定。

## 赞助

<p align="center">如果 Ice 帮你腾出了菜单栏空间，欢迎请 <a href="https://github.com/dplei">@dplei</a> 喝杯咖啡，支持这个分支的维护。</p>

<p align="center">
  <a href="https://afdian.com/a/feedmycode"><img alt="爱发电：微信 / 支付宝" src="https://img.shields.io/badge/%E7%88%B1%E5%8F%91%E7%94%B5-%E5%BE%AE%E4%BF%A1%20%7C%20%E6%94%AF%E4%BB%98%E5%AE%9D-946CE6?style=for-the-badge"></a>
  &nbsp;
  <a href="https://ko-fi.com/dplay0216"><img alt="Ko-fi" src="https://img.shields.io/badge/Ko--fi-Worldwide-FF5E5B?style=for-the-badge&logo=kofi&logoColor=white"></a>
</p>

## 参与和致谢

开发和测试请参考[回归检查说明](script/README.md#ice-bar-regression-checks)。提交 Ice Bar 相关的 PR 时，请附上 macOS 版本和测试步骤。

本分支基于 [Jordan Baird 的原版 Ice](https://github.com/jordanbaird/Ice) 和 [cavaldos/Ice](https://github.com/cavaldos/Ice)。感谢各版本的贡献者。项目采用 [GPL-3.0](LICENSE) 许可证。
