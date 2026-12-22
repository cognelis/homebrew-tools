class SignozCli < Formula
  desc "Query SigNoz logs, metrics and traces"
  homepage "https://github.com/cognelis/signoz-cli"
  license "MIT"

  release = "0.17.0"

  on_macos do
    on_arm do
      url "https://github.com/cognelis/signoz-cli/releases/download/v#{release}/signoz-cli-darwin-arm64", using: :nounzip
      sha256 "16b5931a1780a4c005e90bcdf873ac53b0e69f98e4289cc980c15090af62bfa5"
    end

    on_intel do
      url "https://github.com/cognelis/signoz-cli/releases/download/v#{release}/signoz-cli-darwin-amd64", using: :nounzip
      sha256 "419bdc37774df5bbfb0774e95dbf83bcc69911984c3ff48145bef7bc8fd35160"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cognelis/signoz-cli/releases/download/v#{release}/signoz-cli-linux-arm64", using: :nounzip
      sha256 "155dcd2c2784b73fcf50587498b8e3bff7abe968016f8845a7a56b506f843e0e"
    end

    on_intel do
      url "https://github.com/cognelis/signoz-cli/releases/download/v#{release}/signoz-cli-linux-amd64", using: :nounzip
      sha256 "8588e6433a2a5727a6062cecf61bb8ccef18ad47d85cb5ec780cbcc848ad1361"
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
