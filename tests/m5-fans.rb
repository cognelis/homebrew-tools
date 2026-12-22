# typed: strict
# frozen_string_literal: true

# Run with brew ruby tests/m5-fans.rb. All fan commands use a temporary stub.
require "cask/cask_loader"
require "tmpdir"

abort "Run as a regular user" if Process.uid.zero?

source = File.read(File.expand_path("../Casks/m5-fans.rb", __dir__))
Dir.mktmpdir("fans-test-") do |tmp|
  root = Pathname(tmp)
  helper = root/"m5fans"
  settings = root/"settings"
  log = root/"calls"
  job = root/"owner.plist"
  source = source.gsub("/Library/PrivilegedHelperTools/local.m5fans", tmp)
                 .gsub("/Library/LaunchDaemons/local.m5fans.control.plist", job.to_s)
                 .gsub("/dev/console", tmp)
  cask = Cask::CaskLoader.from_content(source)
  cask.temp = root
  prepare, remove, package, restore = cask.artifacts.to_a
  raise if package.summarize != "Install M5 Fans.pkg"
  raise if remove.directives.fetch(:script) != { executable: helper.to_s, args: ["uninstall"], sudo: true }
  raise unless restore.steps.first.fetch("sudo")
  raise if restore.steps.first["args"].join.include?("/Library/")

  runner = Homebrew::InstallSteps::Runner.new(context: cask)
  steps = restore.steps.map { |step| step.merge("sudo" => false) }
  helper.write("#!/bin/sh\necho \"$*\" >> '#{log}'\n")
  helper.chmod(0755)
  runner.run(steps)
  raise if log.exist?

  settings.write("55 90 8 11\n")
  job.write(<<~PLIST)
    <plist><dict><key>ProgramArguments</key><array>
    <string>helper</string><string>#{Process.uid}</string></array></dict></plist>
  PLIST
  flags = [root/"enabled", root/"full"]
  %w[start full auto].each do |mode|
    (root/"enabled").write("") if mode != "auto"
    (root/"full").write("") if mode == "full"
    runner.run(prepare.steps)
    flags.each { |path| path.unlink if path.exist? }
    runner.run(steps)
    expected = ["config 55 90 8 11"]
    expected.unshift(mode) if mode != "start"
    raise if log.read.lines(chomp: true) != expected

    log.unlink
  end

  (root/"control").write("uninstall 55 90 0 3\n")
  begin
    runner.run(steps)
    raise "Unsafe mode accepted"
  rescue ErrorDuringExecution
    raise if log.exist?
  end
  job.write(job.read.sub(">#{Process.uid}<", ">0<"))
  begin
    runner.run(prepare.steps)
    raise "Different account accepted"
  rescue ErrorDuringExecution
    raise if log.exist?
  end
  puts "Verified account checks, fresh install and mode/range restoration with Homebrew's step runner."
end
