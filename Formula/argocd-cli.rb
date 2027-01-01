class ArgocdCli < Formula
  desc "Inspect and manage Argo CD applications"
  homepage "https://github.com/cognelis/argocd-cli"
  license "MIT"

  release = "0.7.0"

  on_macos do
    on_arm do
      url "https://github.com/cognelis/argocd-cli/releases/download/v#{release}/argocd-cli-#{release}-darwin-arm64.tgz"
      sha256 "1a7b6de6f84d01746fac89e05ffa1d82b2ae109a574c5035a8825b5c669d2b05"
    end

    on_intel do
      url "https://github.com/cognelis/argocd-cli/releases/download/v#{release}/argocd-cli-#{release}-darwin-x64.tgz"
      sha256 "7c88dae9421884f0ec70b1f42428c159b36953e1f5b197c51b87aed267139a39"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cognelis/argocd-cli/releases/download/v#{release}/argocd-cli-#{release}-linux-arm64.tgz"
      sha256 "d597e6c93a7fd7f55c94dede49c2204b6a01d3fdecc5fc1e3cd5ad51f6a92a68"
    end

    on_intel do
      url "https://github.com/cognelis/argocd-cli/releases/download/v#{release}/argocd-cli-#{release}-linux-x64.tgz"
      sha256 "8c681ba712b7f6177e081b3c08e5d38ee0881ec8f655369bfe2606fa93e7b89a"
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
