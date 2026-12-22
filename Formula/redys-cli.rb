class RedysCli < Formula
  desc "Inspect and manage Redis keys with connection profiles"
  homepage "https://github.com/cognelis/redis-cli"
  url "https://github.com/cognelis/redis-cli/archive/refs/tags/v1.4.1.tar.gz"
  sha256 "0c9d1a7eb5b2d748b52f76ee3f0aff8bb4bc99bc8bf8a601a60dec1f7a11e28e"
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
