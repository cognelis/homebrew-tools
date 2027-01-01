class LangfuseCli < Formula
  desc "Query Langfuse traces, observations and prompts"
  homepage "https://github.com/cognelis/langfuse-cli"
  license "MIT"

  release = "4.4.0"

  on_macos do
    on_arm do
      url "https://github.com/cognelis/langfuse-cli/releases/download/v#{release}/langfuse-cli-darwin-arm64", using: :nounzip
      sha256 "af3f7bd762193f258c2c47ce7efaf63974971ea843cd7bbef2676a1f90aad652"
    end

    on_intel do
      url "https://github.com/cognelis/langfuse-cli/releases/download/v#{release}/langfuse-cli-darwin-amd64", using: :nounzip
      sha256 "1590a94f280d57386f06ba33524de4e8d6bf0c79906d5ccc2855d19fe2c00360"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cognelis/langfuse-cli/releases/download/v#{release}/langfuse-cli-linux-arm64", using: :nounzip
      sha256 "5810767843ae674e7150c95017172c0397cdb6b7ddba276b26f0a99a7ce3ef50"
    end

    on_intel do
      url "https://github.com/cognelis/langfuse-cli/releases/download/v#{release}/langfuse-cli-linux-amd64", using: :nounzip
      sha256 "65da2ca2e8b9d57af3e27979d7bcd83837c1d86580a4a59ffe0357cd4c037f02"
    end
  end

  def install
    bin.install File.basename(stable.url) => "langfuse-cli"
    (bin/"langfuse-cli").chmod 0755
    generate_completions_from_executable bin/"langfuse-cli", "completion"
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/langfuse-cli --version").strip
    assert_match "name: langfuse\n", shell_output("#{bin}/langfuse-cli skills show")
  end
end
