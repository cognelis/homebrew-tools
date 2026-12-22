# Cognelis 的 Homebrew 工具仓库

[English](README.md)

## 命令行工具

在 macOS 和 Linux 上使用完整名称即可安装，无需单独执行 `brew tap`。每个配方都会安装 Bash、Zsh 和 Fish 的补全脚本。

| 工具 | 用途 | 安装命令 |
| --- | --- | --- |
| [`argocd-cli`](https://github.com/cognelis/argocd-cli) | 排查部署并管理 Argo CD 应用 | `brew install cognelis/tools/argocd-cli` |
| [`jira-cli`](https://github.com/cognelis/jira-cli) | 用 JQL 查询 Jira Cloud 和 Data Center 工单 | `brew install cognelis/tools/cognelis-jira-cli` |
| [`langfuse-cli`](https://github.com/cognelis/langfuse-cli) | 查询调用链、观测记录和提示词 | `brew install cognelis/tools/langfuse-cli` |
| [`mongodb-cli`](https://github.com/cognelis/mongodb-cli) | 查询文档并管理 MongoDB 集合和索引 | `brew install cognelis/tools/mongodb-cli` |
| [`redys-cli`](https://github.com/cognelis/redis-cli) | 扫描 Redis 键并读取数据 | `brew install cognelis/tools/redys-cli` |
| [`signoz-cli`](https://github.com/cognelis/signoz-cli) | 排查 SigNoz 日志、调用链和指标 | `brew install cognelis/tools/signoz-cli` |

Argo CD、Langfuse、MongoDB 和 SigNoz 直接使用对应系统和架构的发布文件，支持 ARM64 和 x86_64。Argo CD 默认安装标准版。Jira 和 Redys 使用 Homebrew 管理的 Node.js。Redys 也提供 `redis-agent-cli`，安装时按版本库的锁文件下载依赖。

安装 Jira 时请使用 `cognelis/tools/cognelis-jira-cli`，安装后运行 `jira-cli`。它可以与 Homebrew 官方仓库的 `jira-cli` 配方共存，后者提供的命令是 `jira`。若此前通过 npm 全局安装过同一命令，可用 `type -a jira-cli` 检查当前使用的版本来源。

以 Jira 为例，查看内置 Skill、升级和卸载的命令如下。

```sh
jira-cli --version
jira-cli skills show
brew upgrade cognelis/tools/cognelis-jira-cli
brew uninstall cognelis/tools/cognelis-jira-cli
```

## M5 Fans

通过 Homebrew 安装 [M5 Fans](https://github.com/cognelis/m5-fans)。Cask 使用 [GitHub Release](https://github.com/cognelis/m5-fans/releases/latest) 中的同一份 DMG，并校验 SHA-256。

### 安装

需要近期版本的 Homebrew 和 macOS 26 或更高版本。仅支持 **14 英寸 MacBook Pro（M5 Max）**。请用 `sysctl -n hw.model` 确认机型为 `Mac17,7`。先将其他风扇工具切回自动，关闭转速记忆并退出。

```sh
brew install --cask cognelis/tools/m5-fans
m5fans-cli status
```

使用完整名称即可安装，无需额外执行 `brew tap`。安装器会请求管理员授权，装入菜单栏应用、后台服务和 `/usr/local/bin/m5fans-cli`。首次安装默认启用智能温控，温区为 70～80°C。当前版本没有 Apple Developer ID 签名和公证，macOS 可能阻止安装，请先阅读 [Apple 安全提示](https://support.apple.com/zh-cn/102445)。

### 升级与卸载

用安装时的原账户运行 `brew upgrade --cask cognelis/tools/m5-fans`。Homebrew 会暂存模式、温区、提前温差和降速等待时间，安装完成后恢复。

在菜单栏选择“系统自动”或运行 `m5fans-cli auto` 可将风扇交回系统。退出菜单栏应用后后台服务仍在运行。通过 Homebrew 安装的版本请用 `brew uninstall --cask cognelis/tools/m5-fans` 卸载。后台程序必须先恢复系统自动调速，卸载才能完成。

## 维护

CLI 发布后，在对应配方中同步版本和 SHA-256。Argo CD 使用标准版的 `SHA256SUMS`，Langfuse、MongoDB 和 SigNoz 使用 `checksums.txt`。Jira 校验发布的 npm 压缩包，Redys 校验包含 `package-lock.json` 的标签源码包。运行 `brew ruby tests/cli-formulae.rb` 检查四种平台组合。安装后运行 `brew test cognelis/tools/cognelis-jira-cli` 等命令，离线校验版本和内置 Skill。

M5 Fans 的[发布流程](https://github.com/cognelis/m5-fans/blob/main/.github/workflows/release.yml)会更新版本和校验值。可运行 `brew ruby tests/m5-fans.rb` 在临时目录模拟安装及升级，测试不会调节真实风扇。
