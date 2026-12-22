class ArgocdCli < Formula
  desc "Inspect and manage Argo CD applications"
  homepage "https://github.com/cognelis/argocd-cli"
  license "MIT"

  release = "0.6.0"

  on_macos do
    on_arm do
      url "https://github.com/cognelis/argocd-cli/releases/download/v#{release}/argocd-cli-#{release}-darwin-arm64.tgz"
      sha256 "21e1067d21e50835e10b3d8eb9d3de0385ed5ccdb9e7c8e9e35f8ff94c990896"
    end

    on_intel do
      url "https://github.com/cognelis/argocd-cli/releases/download/v#{release}/argocd-cli-#{release}-darwin-x64.tgz"
      sha256 "0fc353bbc6a081ca886ecab8945040efaf1d7aec0a7ac629d843e14936f02094"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cognelis/argocd-cli/releases/download/v#{release}/argocd-cli-#{release}-linux-arm64.tgz"
      sha256 "541c0827952a66fdafb4bacaa12202cf7fcbbc7c07718076a136ebebd2819a42"
    end

    on_intel do
      url "https://github.com/cognelis/argocd-cli/releases/download/v#{release}/argocd-cli-#{release}-linux-x64.tgz"
      sha256 "9f4d28ca829abde189c510bd34990361739b56af7c93df9a08b9ef0956980974"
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
