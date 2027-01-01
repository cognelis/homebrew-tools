class CognelisJiraCli < Formula
  desc "Search Jira Cloud and Data Center issues with JQL"
  homepage "https://github.com/cognelis/jira-cli"
  url "https://github.com/cognelis/jira-cli/releases/download/v0.16.0/cognelis-jira-cli-0.16.0.tgz"
  sha256 "6aa94621f2e2370c55063194dd5a73ea22b92dda3b368b81ceb8ec236f4bf456"
  license "MIT"

  depends_on "node"

  def install
    libexec.install "bin", "dist", "package.json", "skills"
    (bin/"jira-cli").write_env_script libexec/"bin/jira-cli.mjs", PATH: "#{formula_opt_bin("node")}:$PATH"
    generate_completions_from_executable bin/"jira-cli", "completion"
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/jira-cli --version").strip
    assert_match "name: jira-cli\n", shell_output("#{bin}/jira-cli skills show")
  end
end
