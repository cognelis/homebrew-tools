class MongodbCli < Formula
  desc "Query MongoDB and manage collections and indexes"
  homepage "https://github.com/cognelis/mongodb-cli"
  license "MIT"

  release = "0.16.0"

  on_macos do
    on_arm do
      url "https://github.com/cognelis/mongodb-cli/releases/download/v#{release}/mongodb-cli-darwin-arm64", using: :nounzip
      sha256 "f80839e5433981aef1d8cfaefaa9f3a275332797d82a29e0367937cedb41b3d1"
    end

    on_intel do
      url "https://github.com/cognelis/mongodb-cli/releases/download/v#{release}/mongodb-cli-darwin-amd64", using: :nounzip
      sha256 "a338a8ac601ce330112bb37fb2bdd036a1a8f259e0f4255dccbb22f1c8a7df97"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cognelis/mongodb-cli/releases/download/v#{release}/mongodb-cli-linux-arm64", using: :nounzip
      sha256 "72ffc402592b303f4646b8bf3df8b0b0d31d3836560baa311c937b66c4646f44"
    end

    on_intel do
      url "https://github.com/cognelis/mongodb-cli/releases/download/v#{release}/mongodb-cli-linux-amd64", using: :nounzip
      sha256 "e4b4c6c7fe59ebbf282d23922458cde142f51e19a6962ad855ba2ec0428d2546"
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
