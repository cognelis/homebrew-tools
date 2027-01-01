class SignozCli < Formula
  desc "Query SigNoz logs, metrics and traces"
  homepage "https://github.com/cognelis/signoz-cli"
  license "MIT"

  release = "0.17.2"

  on_macos do
    on_arm do
      url "https://github.com/cognelis/signoz-cli/releases/download/v#{release}/signoz-cli-darwin-arm64", using: :nounzip
      sha256 "ecfd77f615355076510bee9380d147a8dbf2e890e4be977433670f6f3bf74e25"
    end

    on_intel do
      url "https://github.com/cognelis/signoz-cli/releases/download/v#{release}/signoz-cli-darwin-amd64", using: :nounzip
      sha256 "445e78bd2ce10525f971fbb8895a314c01dc47e8fe8049bc287c127511c7429e"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cognelis/signoz-cli/releases/download/v#{release}/signoz-cli-linux-arm64", using: :nounzip
      sha256 "b8f25e44b97a8aca4ad316761cf8f9a711ee87da41008bc6ef39ad77a1ef417f"
    end

    on_intel do
      url "https://github.com/cognelis/signoz-cli/releases/download/v#{release}/signoz-cli-linux-amd64", using: :nounzip
      sha256 "a21ae7aab36087abfeb93a8668540708cf793d2f821465a77e486cd2a51b01d2"
    end
  end

  def install
    bin.install File.basename(stable.url) => "signoz-cli"
    (bin/"signoz-cli").chmod 0755
    generate_completions_from_executable bin/"signoz-cli", "completion"
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/signoz-cli --version").strip
    assert_match "name: signoz-cli\n", shell_output("#{bin}/signoz-cli skills show")
  end
end
