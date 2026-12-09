# frozen_string_literal: true

cask "envctl" do
  on_macos do
    on_arm do
      version "0.9.1"
      sha256 "6cce4264ecc42557834bd1f04b62fe0fcd39747a6f2c689cb8c3a2102015f16e"
      url "https://github.com/kjanat/envctl/releases/download/v#{version}/envctl-darwin-arm64"
    end
    on_intel do
      version "0.9.1"
      sha256 "d89937686b48e549b7f945352cc7350bfac27094a449f645b5f5b80d703464e9"
      url "https://github.com/kjanat/envctl/releases/download/v#{version}/envctl-darwin-amd64"
    end
  end
  on_linux do
    on_arm do
      version "0.9.1"
      sha256 "0ac9d051afc09dc816b056f09bc449954ae283cd2eac9d4e1e1e9e7e1ca4deac"
      url "https://github.com/kjanat/envctl/releases/download/v#{version}/envctl-linux-arm64"
    end
    on_intel do
      version "0.9.1"
      sha256 "09c128fbb4c21df8f540017831995ed0ed11e65b73e1287f80fee3953aafdb3d"
      url "https://github.com/kjanat/envctl/releases/download/v#{version}/envctl-linux-amd64"
    end
  end

  name "envctl"
  desc "Manage keys in env files"
  homepage "https://github.com/kjanat/envctl"

  livecheck do
    url :url
    strategy :github_latest
  end

  container type: :naked

  binary "envctl"
  manpage "envctl.1"
  pwsh_completion "_envctl.ps1"
  generate_completions_from_executable "envctl", "completions",
                                       base_name: "envctl",
                                       shells:    [:bash, :zsh, :fish]
  artifact "envctl.psm1", target: "#{HOMEBREW_PREFIX}/share/powershell/Modules/envctl/envctl.psm1"

  # Releases contain only the binary; CI checks this manual against the release tag.
  preflight_steps([{
    type:      "write",
    path:      { base: "staged_path", path: "envctl.1" },
    content:   (Tap.fetch("kjanat/tap").path/"manpages/envctl/envctl.1").read,
    overwrite: true,
  }])
  preflight_steps do
    move "envctl-*", "envctl", source_glob: true
    set_permissions "envctl", "755", recursive: false
    mkdir_p "etc/bash_completion.d", base: :homebrew_prefix
    mkdir_p "share/zsh/site-functions", base: :homebrew_prefix
    mkdir_p "share/fish/vendor_completions.d", base: :homebrew_prefix
    mkdir_p "share/pwsh/completions", base: :homebrew_prefix
    on_macos do
      run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{staged_path}}"]
    end
    run "{{staged_path}}/envctl", args: ["module", "pwsh"], stdout_path: "envctl.psm1"
    # Homebrew's completion generator passes "powershell", but envctl requires "pwsh".
    run "{{staged_path}}/envctl", args: ["completions", "pwsh"], stdout_path: "_envctl.ps1"
  end

  zap :not_required

  caveats <<~EOS
    Bash completions require Bash 4 or newer. macOS includes Bash 3.2.
    To use them, install Homebrew Bash and start it:
      brew install bash
      #{HOMEBREW_PREFIX}/bin/bash
    Then load the completion in that shell:
      source #{HOMEBREW_PREFIX}/etc/bash_completion.d/envctl
    Load PowerShell completions from your profile:
      . (Join-Path (brew --prefix) 'share/pwsh/completions/_envctl.ps1')
    Load the generated PowerShell cmdlets with:
      Import-Module (Join-Path (brew --prefix) 'share/powershell/Modules/envctl/envctl.psm1')
  EOS
end
