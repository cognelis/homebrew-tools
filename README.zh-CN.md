# Cognelis 的 Homebrew 工具仓库

[English](README.md)

通过 Homebrew 安装 [M5 Fans](https://github.com/cognelis/m5-fans)。Cask 使用 [GitHub Release](https://github.com/cognelis/m5-fans/releases/latest) 中的同一份 DMG，并校验 SHA-256。

## 安装

需要近期版本的 Homebrew 和 macOS 26 或更高版本。仅支持 **14 英寸 MacBook Pro（M5 Max）**。请用 `sysctl -n hw.model` 确认机型为 `Mac17,7`。先将其他风扇工具切回自动，关闭转速记忆并退出。

```sh
brew install --cask cognelis/tools/m5-fans
m5fans-cli status
```

使用完整名称即可安装，无需额外执行 `brew tap`。安装器会请求管理员授权，装入菜单栏应用、后台服务和 `/usr/local/bin/m5fans-cli`。首次安装默认启用智能温控，温区为 70～80°C。当前版本没有 Apple Developer ID 签名和公证，macOS 可能阻止安装，请先阅读 [Apple 安全提示](https://support.apple.com/zh-cn/102445)。

## 升级与卸载

用安装时的原账户运行 `brew upgrade --cask cognelis/tools/m5-fans`。Homebrew 会暂存模式、温区、提前温差和降速等待时间，安装完成后恢复。

在菜单栏选择“系统自动”或运行 `m5fans-cli auto` 可将风扇交回系统。退出菜单栏应用后后台服务仍在运行。通过 Homebrew 安装的版本请用 `brew uninstall --cask cognelis/tools/m5-fans` 卸载。后台程序必须先恢复系统自动调速，卸载才能完成。

## 维护

M5 Fans 的[发布流程](https://github.com/cognelis/m5-fans/blob/main/.github/workflows/release.yml)会更新版本和校验值。可运行 `brew ruby tests/m5-fans.rb` 在临时目录模拟安装及升级，测试不会调节真实风扇。
