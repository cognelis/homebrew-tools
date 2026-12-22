class MongodbCli < Formula
  desc "Query MongoDB and manage collections and indexes"
  homepage "https://github.com/cognelis/mongodb-cli"
  license "MIT"

  release = "0.16.1"

  on_macos do
    on_arm do
      url "https://github.com/cognelis/mongodb-cli/releases/download/v#{release}/mongodb-cli-darwin-arm64", using: :nounzip
      sha256 "5dda5f1cdfe821c85edf9892314a003acbff61f1c3f0364a76b5cf830631bac2"
    end

    on_intel do
      url "https://github.com/cognelis/mongodb-cli/releases/download/v#{release}/mongodb-cli-darwin-amd64", using: :nounzip
      sha256 "befcb1c3657d0d097274caea66ab86a8bb0a86506a92ed08c378af1c77947b3e"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cognelis/mongodb-cli/releases/download/v#{release}/mongodb-cli-linux-arm64", using: :nounzip
      sha256 "fdc6bd9d433e74401d6c8a26d82f3931d1b202a787b2bbafde962021df7474bc"
    end

    on_intel do
      url "https://github.com/cognelis/mongodb-cli/releases/download/v#{release}/mongodb-cli-linux-amd64", using: :nounzip
      sha256 "106c0ac34374c9fab44c78ea25f79d771c75cc91867f1be875bb93ae0d0873d8"
    end
  end

  def install
    bin.install File.basename(stable.url) => "mongodb-cli"
    (bin/"mongodb-cli").chmod 0755
    generate_completions_from_executable bin/"mongodb-cli", "completion"
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/mongodb-cli --version").strip
    assert_match "name: mongodb-cli\n", shell_output("#{bin}/mongodb-cli skills show")
  end
end
