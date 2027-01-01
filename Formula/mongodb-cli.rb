class MongodbCli < Formula
  desc "Query MongoDB and manage collections and indexes"
  homepage "https://github.com/cognelis/mongodb-cli"
  license "MIT"

  release = "0.16.2"

  on_macos do
    on_arm do
      url "https://github.com/cognelis/mongodb-cli/releases/download/v#{release}/mongodb-cli-darwin-arm64", using: :nounzip
      sha256 "44ff89c50bd414b61d93a0eb7c7b6eb063f4fdfc70cdb8b2873f3352a4512353"
    end

    on_intel do
      url "https://github.com/cognelis/mongodb-cli/releases/download/v#{release}/mongodb-cli-darwin-amd64", using: :nounzip
      sha256 "efa8746f4858ee3469ae9dd956db3457b5610f72b9163c3b0ebabdb7f73caa97"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cognelis/mongodb-cli/releases/download/v#{release}/mongodb-cli-linux-arm64", using: :nounzip
      sha256 "eeaa15e6df4a69548306b8dc4666c7e71e3df1633110106fb3c35d8d01ca2967"
    end

    on_intel do
      url "https://github.com/cognelis/mongodb-cli/releases/download/v#{release}/mongodb-cli-linux-amd64", using: :nounzip
      sha256 "2ccf048c9b2a0a64e33aef74d716342598a402d821da1f2eb96fe4f5f886e410"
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
