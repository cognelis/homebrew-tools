class ArgocdCli < Formula
  desc "Inspect and manage Argo CD applications"
  homepage "https://github.com/cognelis/argocd-cli"
  license "MIT"

  release = "0.6.1"

  on_macos do
    on_arm do
      url "https://github.com/cognelis/argocd-cli/releases/download/v#{release}/argocd-cli-#{release}-darwin-arm64.tgz"
      sha256 "7c98a9501b76b25512e7b500fd777b2218e045657825bc7393c36bef16c386e1"
    end

    on_intel do
      url "https://github.com/cognelis/argocd-cli/releases/download/v#{release}/argocd-cli-#{release}-darwin-x64.tgz"
      sha256 "d2eb6bbd1f56494bd757c5320c75b184aa2e7eeb5236a6c72f557248c02cf003"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cognelis/argocd-cli/releases/download/v#{release}/argocd-cli-#{release}-linux-arm64.tgz"
      sha256 "a222563ab9e8dc24d0d491dd6b97d3283e38bc0798a111dc4b93679112e57d79"
    end

    on_intel do
      url "https://github.com/cognelis/argocd-cli/releases/download/v#{release}/argocd-cli-#{release}-linux-x64.tgz"
      sha256 "d866478fd3db87e80794e0c6c314ae9ecbb522ae9b163304039c06fd8098fdb1"
    end
  end

  def install
    bin.install "bin/argocd-cli"
    doc.install "THIRD_PARTY_NOTICES.md"
    generate_completions_from_executable bin/"argocd-cli", "completion"
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/argocd-cli --version").strip
    assert_match "name: argocd-cli\n", shell_output("#{bin}/argocd-cli skills show")
  end
end
