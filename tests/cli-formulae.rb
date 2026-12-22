# typed: strict
# frozen_string_literal: true

# Run with brew ruby tests/cli-formulae.rb. Resolves all targets without running foreign binaries.
require "formulary"
require "simulate_system"

root = Pathname(__dir__).parent
formulae = %w[argocd-cli cognelis-jira-cli langfuse-cli mongodb-cli redys-cli signoz-cli]

# Homebrew checks aliases when looking for installed kegs. Core already owns jira-cli.
raise "Jira alias conflicts with Homebrew core" if (root/"Aliases/jira-cli").symlink?

%w[README.md README.zh-CN.md].each do |doc|
  commands = (root/doc).read.scan(%r{brew install cognelis/tools/[\w-]+})
  expected = formulae.map { |name| "brew install cognelis/tools/#{name}" }
  raise "#{doc} must use the canonical formula names" if commands.sort != expected.sort
end

platforms = { macos: "darwin", linux: "linux" }
cpus = { arm: "arm64", intel: "amd64" }
targets = platforms.keys.product(cpus.keys)
formulae.each do |name|
  path = root/"Formula"/"#{name}.rb"
  hashes = targets.map do |os, arch|
    Homebrew::SimulateSystem.with(os: os, arch: arch) do
      formula = Formulary.from_path(path)
      version = formula.version
      platform = platforms.fetch(os)
      cpu = cpus.fetch(arch)
      asset = case name
      when "argocd-cli"
        cpu = "x64" if arch == :intel
        "argocd-cli-#{version}-#{platform}-#{cpu}.tgz"
      when "cognelis-jira-cli"
        "cognelis-jira-cli-#{version}.tgz"
      when "redys-cli"
        "v#{version}.tar.gz"
      else
        "#{name}-#{platform}-#{cpu}"
      end

      repo = name.delete_prefix("cognelis-").sub("redys-cli", "redis-cli")
      base = "https://github.com/cognelis/#{repo}"
      url = if name == "redys-cli"
        "#{base}/archive/refs/tags/#{asset}"
      else
        "#{base}/releases/download/v#{version}/#{asset}"
      end
      raise "#{name} (#{os}, #{arch}) should fetch #{url}" if formula.stable.url != url

      digest = formula.stable.checksum.to_s
      raise "Missing checksum for #{asset}" unless digest.match?(/\A[0-9a-f]{64}\z/)

      digest
    end
  end

  count = %w[cognelis-jira-cli redys-cli].include?(name) ? 1 : 4
  raise "Unexpected checksum count for #{name}" if hashes.uniq.size != count

  puts "#{name} resolved all four targets"
end
