# Cognelis Homebrew Tools

[简体中文](README.zh-CN.md)

## Command-line tools

Install on macOS or Linux using the full formula name. Homebrew taps the repository automatically and installs Bash, Zsh and Fish completions.

| Tool | Purpose | Install |
| --- | --- | --- |
| [`argocd-cli`](https://github.com/cognelis/argocd-cli) | Inspect deployments and manage Argo CD applications | `brew install cognelis/tools/argocd-cli` |
| [`jira-cli`](https://github.com/cognelis/jira-cli) | Search Jira Cloud and Data Center issues with JQL | `brew install cognelis/tools/cognelis-jira-cli` |
| [`langfuse-cli`](https://github.com/cognelis/langfuse-cli) | Query traces, observations and prompts | `brew install cognelis/tools/langfuse-cli` |
| [`mongodb-cli`](https://github.com/cognelis/mongodb-cli) | Query documents and manage MongoDB collections and indexes | `brew install cognelis/tools/mongodb-cli` |
| [`redys-cli`](https://github.com/cognelis/redis-cli) | Scan keys and inspect Redis values | `brew install cognelis/tools/redys-cli` |
| [`signoz-cli`](https://github.com/cognelis/signoz-cli) | Explore SigNoz logs, traces and metrics | `brew install cognelis/tools/signoz-cli` |

Argo CD, Langfuse, MongoDB and SigNoz use the upstream ARM64 or x86_64 release for your platform. Argo CD installs the standard edition. Jira and Redys use Homebrew’s Node.js. Redys also provides `redis-agent-cli` and installs dependencies from the upstream lockfile.

Install Jira with `cognelis/tools/cognelis-jira-cli` and run it with `jira-cli`. This formula can coexist with Homebrew core’s `jira-cli` formula, which provides the `jira` command. If you installed the same tool globally with npm, use `type -a jira-cli` to see which copy your shell runs.

For example, use these commands to inspect the bundled Skill, upgrade Jira or remove it.

```sh
jira-cli --version
jira-cli skills show
brew upgrade cognelis/tools/cognelis-jira-cli
brew uninstall cognelis/tools/cognelis-jira-cli
```

## M5 Fans

Install [M5 Fans](https://github.com/cognelis/m5-fans) with Homebrew. The cask uses the same DMG as [GitHub Releases](https://github.com/cognelis/m5-fans/releases/latest) and verifies its SHA-256 checksum.

### Install

Use an up-to-date Homebrew on macOS 26 or later. Only the **14-inch MacBook Pro with M5 Max** is supported. Check that `sysctl -n hw.model` prints `Mac17,7`. Set other fan utilities to automatic, turn off saved overrides and quit them.

```sh
brew install --cask cognelis/tools/m5-fans
m5fans-cli status
```

The full name selects this cask directly. A separate `brew tap` is unnecessary. The installer requests administrator approval for the menu bar app, privileged service and `/usr/local/bin/m5fans-cli`. New installations use Smart mode at 70–80°C. The build has no Apple Developer ID signature or notarization. macOS may block it. Review [Apple’s guidance](https://support.apple.com/en-us/102445) before installing.

### Upgrade or remove

Run `brew upgrade --cask cognelis/tools/m5-fans` from the original login account. Homebrew temporarily saves the mode, temperature range, lead and slowdown delay, then restores them after installation.

To return control to macOS, select **System** or run `m5fans-cli auto`. Quitting the app leaves the service running. To remove a Homebrew installation, run `brew uninstall --cask cognelis/tools/m5-fans`. The helper must restore automatic control before removal can finish.

## Maintenance

### Automated CLI updates

Each CLI's release workflow calls [the formula check](.github/workflows/verify-cli.yml) after npm publication. If npm still reports an older `latest`, the check retries with up to five minutes of total backoff. A newer version fails the check immediately. The check verifies the exact tag and installs the candidate from a local tap on macOS. The CLI repositories need only read access.

[Sync CLI releases](https://github.com/cognelis/homebrew-tools/actions/workflows/sync.yml) checks npm every ten minutes. GitHub can delay scheduled runs. Each changed package runs independently. The tap requires matching stable npm `latest` and GitHub releases, checks the downloaded files, resolves all four OS and CPU combinations and runs `brew test` on Linux x86_64. The tap runs independently of the macOS job queue. A separate runner rechecks the tested formula digest before pushing to `main` with this repository's token. Unchanged versions produce no commits. Older versions and new checksums for an existing version are rejected.

- Argo CD uses the standard archives in `SHA256SUMS`. Langfuse, MongoDB and SigNoz use `checksums.txt`. Each download must also match its GitHub asset digest.
- Jira and Redys check the published tarball against npm integrity. Redys also compares the tagged source files to the npm package and verifies its lockfile version.

To retry without republishing to npm, run **Sync CLI releases → Run workflow** on `main`. This rechecks all six packages and publishes any verified upgrades. Pushes to the tap only run checks. GitHub may disable schedules after 60 days of repository inactivity. Re-enable the workflow in Actions if needed.

From this repository, run the following checks with Python 3.10+ and Homebrew. The last command prepares a local diff for one CLI without pushing.

```sh
python3 -m unittest discover -s tests -p 'test_sync.py'
python3 scripts/sync.py plan
brew ruby tests/cli-formulae.rb
python3 scripts/sync.py prepare jira-cli
```

### M5 Fans

M5 Fans publishes version and checksum updates from its [release workflow](https://github.com/cognelis/m5-fans/blob/main/.github/workflows/release.yml). Run `brew ruby tests/m5-fans.rb` to check the cask steps using a temporary stand-in for the helper. The test does not control real fans.
