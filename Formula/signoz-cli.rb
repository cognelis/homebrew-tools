class SignozCli < Formula
  desc "Query SigNoz logs, metrics and traces"
  homepage "https://github.com/cognelis/signoz-cli"
  license "MIT"

  release = "0.17.1"

  on_macos do
    on_arm do
      url "https://github.com/cognelis/signoz-cli/releases/download/v#{release}/signoz-cli-darwin-arm64", using: :nounzip
      sha256 "f3445f6892f8d131409f47b5aa2beaf36aaf1123ad1cf62901d15d0619d69342"
    end

    on_intel do
      url "https://github.com/cognelis/signoz-cli/releases/download/v#{release}/signoz-cli-darwin-amd64", using: :nounzip
      sha256 "70c905616ad47451861dff1151495db3132b852dddbb86b0a1f24e86873f8b48"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cognelis/signoz-cli/releases/download/v#{release}/signoz-cli-linux-arm64", using: :nounzip
      sha256 "0231fac5cef1dcbd772628dfa6f7a11261d8efc0094d2b633b14396eaeb5ea29"
    end

    on_intel do
      url "https://github.com/cognelis/signoz-cli/releases/download/v#{release}/signoz-cli-linux-amd64", using: :nounzip
      sha256 "54ff0c23612b25e95ad00f71e14b95a6c526933d56c2b0e491bbd0dc71bbca0e"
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
