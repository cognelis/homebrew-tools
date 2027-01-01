class RedysCli < Formula
  desc "Inspect and manage Redis keys with connection profiles"
  homepage "https://github.com/cognelis/redis-cli"
  url "https://github.com/cognelis/redis-cli/archive/refs/tags/v1.4.2.tar.gz"
  sha256 "2bc04b319c2e777c03399f65908cd0f192bb2bd5d480ca1fcb3808edd06f9d3e"
  license "MIT"

  depends_on "node"

  def install
    system "npm", "ci", *std_npm_args(prefix: false), "--omit=dev", "--no-audit", "--no-fund"
    libexec.install "bin", "node_modules", "package.json", "skills", "src"
    (bin/"redys-cli").write_env_script libexec/"bin/redys-cli.js", PATH: "#{formula_opt_bin("node")}:$PATH"
    bin.install_symlink bin/"redys-cli" => "redis-agent-cli"
    generate_completions_from_executable bin/"redys-cli", "completion"
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/redys-cli --version").strip
    assert_match "name: redys-cli\n", shell_output("#{bin}/redys-cli skills show")
  end
end
