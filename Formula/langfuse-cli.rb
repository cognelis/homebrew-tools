class LangfuseCli < Formula
  desc "Query Langfuse traces, observations and prompts"
  homepage "https://github.com/cognelis/langfuse-cli"
  license "MIT"

  release = "4.3.0"

  on_macos do
    on_arm do
      url "https://github.com/cognelis/langfuse-cli/releases/download/v#{release}/langfuse-cli-darwin-arm64", using: :nounzip
      sha256 "1dc7528cde3d95e3ed9b364dca904eac09d6f638c2798a93890ae678dd99daca"
    end

    on_intel do
      url "https://github.com/cognelis/langfuse-cli/releases/download/v#{release}/langfuse-cli-darwin-amd64", using: :nounzip
      sha256 "2deed2955f17f0029d42c21e7ae6246d9a0cd256cd33321911dc2a49d75d7086"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cognelis/langfuse-cli/releases/download/v#{release}/langfuse-cli-linux-arm64", using: :nounzip
      sha256 "da62f40270fc9778216b7d362e63a14608510803a6ad0f38408c9b4067adf2f5"
    end

    on_intel do
      url "https://github.com/cognelis/langfuse-cli/releases/download/v#{release}/langfuse-cli-linux-amd64", using: :nounzip
      sha256 "42765ef4b6a0f7687e36bb9f35cd1dd95b999d3002b2363efc9870d6bfd0acb4"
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
