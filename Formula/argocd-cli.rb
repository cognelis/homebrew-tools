class ArgocdCli < Formula
  desc "Inspect and manage Argo CD applications"
  homepage "https://github.com/cognelis/argocd-cli"
  license "MIT"

  release = "0.6.2"

  on_macos do
    on_arm do
      url "https://github.com/cognelis/argocd-cli/releases/download/v#{release}/argocd-cli-#{release}-darwin-arm64.tgz"
      sha256 "1e935d4b43922a2760ba158e0bb57cb90d2b9c4330cd65b87cbdbacdc7d33436"
    end

    on_intel do
      url "https://github.com/cognelis/argocd-cli/releases/download/v#{release}/argocd-cli-#{release}-darwin-x64.tgz"
      sha256 "257038588a4f1c8da4a19b415ca7c7ad5efc85993ab2affac9ea7a0755fa9270"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cognelis/argocd-cli/releases/download/v#{release}/argocd-cli-#{release}-linux-arm64.tgz"
      sha256 "1e527a77b5fd05b4e63501d9083cc776a1afc343ebe764d96eb4f49ca29c9881"
    end

    on_intel do
      url "https://github.com/cognelis/argocd-cli/releases/download/v#{release}/argocd-cli-#{release}-linux-x64.tgz"
      sha256 "c1d07f902c3775cad357bdbfb23f5728aad327e3fbb76d655de61b68fc50b74f"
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
