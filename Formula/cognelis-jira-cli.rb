class CognelisJiraCli < Formula
  desc "Search Jira Cloud and Data Center issues with JQL"
  homepage "https://github.com/cognelis/jira-cli"
  url "https://github.com/cognelis/jira-cli/releases/download/v0.15.0/cognelis-jira-cli-0.15.0.tgz"
  sha256 "09145a1e6de32913f22877a0fa97eda997dbec566a9d4994e7c3787fbff69efb"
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
