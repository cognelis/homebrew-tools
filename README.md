# Cognelis Homebrew Tools

[简体中文](README.zh-CN.md)

Install [M5 Fans](https://github.com/cognelis/m5-fans) with Homebrew. The cask uses the same DMG as [GitHub Releases](https://github.com/cognelis/m5-fans/releases/latest) and verifies its SHA-256 checksum.

## Install

Use an up-to-date Homebrew on macOS 26 or later. Only the **14-inch MacBook Pro with M5 Max** is supported. Check that `sysctl -n hw.model` prints `Mac17,7`. Set other fan utilities to automatic, turn off saved overrides and quit them.

```sh
brew install --cask cognelis/tools/m5-fans
m5fans-cli status
```

The full name selects this cask directly. A separate `brew tap` is unnecessary. The installer requests administrator approval for the menu bar app, privileged service and `/usr/local/bin/m5fans-cli`. New installations use Smart mode at 70–80°C. The build has no Apple Developer ID signature or notarization. macOS may block it. Review [Apple’s guidance](https://support.apple.com/en-us/102445) before installing.

## Upgrade or remove

Run `brew upgrade --cask cognelis/tools/m5-fans` from the original login account. Homebrew temporarily saves the mode, temperature range, lead and slowdown delay, then restores them after installation.

To return control to macOS, select **System** or run `m5fans-cli auto`. Quitting the app leaves the service running. To remove a Homebrew installation, run `brew uninstall --cask cognelis/tools/m5-fans`. The helper must restore automatic control before removal can finish.

## Maintenance

M5 Fans publishes version and checksum updates from its [release workflow](https://github.com/cognelis/m5-fans/blob/main/.github/workflows/release.yml). Run `brew ruby tests/m5-fans.rb` to check the cask steps using a temporary stand-in for the helper. The test does not control real fans.
