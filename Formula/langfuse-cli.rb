class LangfuseCli < Formula
  desc "Query Langfuse traces, observations and prompts"
  homepage "https://github.com/cognelis/langfuse-cli"
  license "MIT"

  release = "4.3.2"

  on_macos do
    on_arm do
      url "https://github.com/cognelis/langfuse-cli/releases/download/v#{release}/langfuse-cli-darwin-arm64", using: :nounzip
      sha256 "8ba5fdcdd606e0721322618c60de9d1e657d1b08e0574aef0be576ec739aad01"
    end

    on_intel do
      url "https://github.com/cognelis/langfuse-cli/releases/download/v#{release}/langfuse-cli-darwin-amd64", using: :nounzip
      sha256 "b294031ccf7bacac22c57fdb32d67cf860cd14d37f408a2cca97dc0511ebea20"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cognelis/langfuse-cli/releases/download/v#{release}/langfuse-cli-linux-arm64", using: :nounzip
      sha256 "4428e86fea44e05df7bf4c54c7d75ec1430d604b411a1e09b26c163a2f7c6092"
    end

    on_intel do
      url "https://github.com/cognelis/langfuse-cli/releases/download/v#{release}/langfuse-cli-linux-amd64", using: :nounzip
      sha256 "f20ccd7773df9f2a2fdd8a67abd7bbb44c384e0c4eb1dbfe8f63ad77f3c50f5e"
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
