class CognelisJiraCli < Formula
  desc "Search Jira Cloud and Data Center issues with JQL"
  homepage "https://github.com/cognelis/jira-cli"
  url "https://github.com/cognelis/jira-cli/releases/download/v0.15.1/cognelis-jira-cli-0.15.1.tgz"
  sha256 "b9a4d4a86ff16e95e803cf50948fcc97e96afd4968ffab809d81ef655265eb26"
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
