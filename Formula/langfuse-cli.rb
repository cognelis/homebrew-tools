class LangfuseCli < Formula
  desc "Query Langfuse traces, observations and prompts"
  homepage "https://github.com/cognelis/langfuse-cli"
  license "MIT"

  release = "4.3.1"

  on_macos do
    on_arm do
      url "https://github.com/cognelis/langfuse-cli/releases/download/v#{release}/langfuse-cli-darwin-arm64", using: :nounzip
      sha256 "0cafb47c0388df865f84522b8847584c1647cc9062c181e924ef61525ad44131"
    end

    on_intel do
      url "https://github.com/cognelis/langfuse-cli/releases/download/v#{release}/langfuse-cli-darwin-amd64", using: :nounzip
      sha256 "d41d902362afe86b253718cd2369daa6a507f2be854903359a27394ce56c8de6"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cognelis/langfuse-cli/releases/download/v#{release}/langfuse-cli-linux-arm64", using: :nounzip
      sha256 "3c37b0c4bb103bd149510815a299edbdf9928e1aa99b2b24fbe4085b48260d40"
    end

    on_intel do
      url "https://github.com/cognelis/langfuse-cli/releases/download/v#{release}/langfuse-cli-linux-amd64", using: :nounzip
      sha256 "e88c52fd07d658ee89ec848035f77bf16cf87ccfe9a3980871bcb07fb7b4bc64"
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
