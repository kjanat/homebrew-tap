# frozen_string_literal: true

cask "shellcheck" do
  on_macos do
    on_arm do
      version "0.12.0"
      sha256 "4ea9ce683eb2a3350fb87940161b0c2c15e5d98dff3f410860401c9c9664c11a"
      url "https://github.com/koalaman/shellcheck/releases/download/v#{version}/shellcheck-v#{version}.darwin.aarch64.tar.xz"
    end
    on_intel do
      version "0.12.0"
      sha256 "31b90f7479ff233e612e5a30b8120bd16194bc7453e9dfdbec40328ad791850a"
      url "https://github.com/koalaman/shellcheck/releases/download/v#{version}/shellcheck-v#{version}.darwin.x86_64.tar.xz"
    end
  end
  on_linux do
    on_arm do
      version "0.12.0"
      sha256 "ce1d8583a588c1065afc6808ee2d80746d463228323281e625300b3c5df35491"
      url "https://github.com/koalaman/shellcheck/releases/download/v#{version}/shellcheck-v#{version}.linux.aarch64.tar.xz"
    end
    on_intel do
      version "0.12.0"
      sha256 "28827970d4166f58329182a0593f506ea54b40e34f18414ff43392baff9dc754"
      url "https://github.com/koalaman/shellcheck/releases/download/v#{version}/shellcheck-v#{version}.linux.x86_64.tar.xz"
    end
  end

  name "ShellCheck"
  desc "Static analysis tool for shell scripts, distributed as an upstream binary"
  homepage "https://www.shellcheck.net/"

  livecheck do
    url :url
    strategy :github_latest
  end

  binary "shellcheck-v#{version}/shellcheck"
  bash_completion "shellcheck.bash", target: "shellcheck"
  zsh_completion "_shellcheck"
  fish_completion "shellcheck.fish"
  artifact "shellcheck.ps1",
           target: "#{HOMEBREW_PREFIX}/share/powershell/completions/shellcheck.ps1"

  # Embed the files so serialized install steps do not depend on the tap path.
  preflight_steps({
    "bash/shellcheck"           => "shellcheck.bash",
    "fish/shellcheck.fish"      => "shellcheck.fish",
    "zsh/_shellcheck"           => "_shellcheck",
    "powershell/shellcheck.ps1" => "shellcheck.ps1",
  }.map do |source, target|
    {
      type:      "write",
      path:      { base: "staged_path", path: target },
      content:   (Tap.fetch("kjanat/tap").path/"completions/shellcheck"/source).read,
      overwrite: true,
    }
  end)
  preflight_steps do
    on_macos do
      run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{staged_path}}"]
    end
  end

  caveats <<~EOS
    Homebrew installs completions for bash, zsh, and fish automatically.
    PowerShell completion is installed to
      #{HOMEBREW_PREFIX}/share/powershell/completions/shellcheck.ps1
    Load it from your PowerShell profile:
      . (Join-Path (brew --prefix) 'share/powershell/completions/shellcheck.ps1')
  EOS
end
