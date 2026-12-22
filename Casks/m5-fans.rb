cask "m5-fans" do
  version "1.6.0"
  sha256 "3237d31bcb5a66c358d4645f722f790f23e69510cc0685a3468faed3eccee6e2"

  url "https://github.com/cognelis/m5-fans/releases/download/v#{version}/M5-Fans-#{version}-arm64.dmg"
  name "M5 Fans"
  desc "Menu bar monitor and dual-fan control for the 14-inch MacBook Pro with M5 Max"
  homepage "https://github.com/cognelis/m5-fans"

  depends_on arch: :arm64
  depends_on macos: :tahoe

  pkg "Install M5 Fans.pkg"

  # Homebrew shares its private temp directory across an upgrade or reinstall.
  postflight_steps do
    if_path_exists "control", base: :temp do
      run "/bin/sh", args: ["-eu", "-c", <<~SH], stdin_path: "{{temp}}/control", sudo: true
        cli=/Library/PrivilegedHelperTools/local.m5fans/m5fans
        read -r mode low high lead delay
        case "$mode" in
          auto|full) "$cli" "$mode" ;;
          start) ;;
          *) exit 1 ;;
        esac
        "$cli" config "$low" "$high" "$lead" "$delay"
      SH
    end
  end

  uninstall_preflight_steps do
    run "/bin/sh", args: ["-eu", "-c", <<~SH], stdout_path: "{{temp}}/control"
      owner=$(/usr/bin/plutil -extract ProgramArguments.1 raw /Library/LaunchDaemons/local.m5fans.control.plist)
      if [ "$owner" != "$(/usr/bin/id -u)" ] || [ "$owner" != "$(/usr/bin/stat -f %u /dev/console)" ]; then
        echo "Use the M5 Fans installation account at the Mac console." >&2
        exit 1
      fi
      cd /Library/PrivilegedHelperTools/local.m5fans
      mode=start
      if [ ! -f enabled ]; then mode=auto
      elif [ -f full ]; then mode=full; fi
      printf '%s ' "$mode"
      /bin/cat settings
    SH
  end

  uninstall quit:    "local.m5fans.menu",
            script:  {
              executable: "/Library/PrivilegedHelperTools/local.m5fans/m5fans",
              args:       ["uninstall"],
              sudo:       true,
            },
            pkgutil: "^local\\.m5fans\\.installer$"

  caveats <<~EOS
    Requires Mac17,7. Check with sysctl -n hw.model before installing.
    Set other fan utilities to automatic and quit them first.
    Installs a privileged service and /usr/local/bin/m5fans-cli.
    Use m5fans-cli status to check both fans. Quitting the app leaves the service running.
  EOS
end
