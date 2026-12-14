# frozen_string_literal: true

cask "svg" do
  on_macos do
    on_arm do
      version "0.7.1"
      sha256 "5b56dcefb4a6f3612eff190fbfe7e5aa849d0e496fce671b3ecc16c0390fa432"
      url "https://github.com/kjanat/svg/releases/download/v#{version}/svg-v#{version}-aarch64-apple-darwin.tar.gz"
    end
    on_intel do
      version "0.7.1"
      sha256 "a986f5c4667e0e1c318fa849c8273f66568f9be207eed06e4d09672192650089"
      url "https://github.com/kjanat/svg/releases/download/v#{version}/svg-v#{version}-x86_64-apple-darwin.tar.gz"
    end
  end
  on_linux do
    on_arm do
      version "0.7.1"
      sha256 "63ceacfcf06c70ffa19b9a5cae8543fc7fd0201a752c20cb5871829ab0902e3c"
      url "https://github.com/kjanat/svg/releases/download/v#{version}/svg-v#{version}-aarch64-unknown-linux-musl.tar.gz"
    end
    on_intel do
      version "0.7.1"
      sha256 "aea28b9e266b8227a8e41f0a248b45d7826492693ccfbf2bc6bcbd554d6881b2"
      url "https://github.com/kjanat/svg/releases/download/v#{version}/svg-v#{version}-x86_64-unknown-linux-musl.tar.gz"
    end
  end

  name "svg"
  desc "Language server and command-line tools for SVG"
  homepage "https://github.com/kjanat/svg"

  livecheck do
    url :url
    strategy :github_latest
  end

  binary "svg-language-server"
  binary "svg-format"
  binary "svg-lint"

  # Releases through 0.5.2 do not contain completion scripts.
  completions_available = Gem::Version.new(version) > Gem::Version.new("0.5.2")
  if completions_available
    %w[svg-format svg-lint svg-language-server].each do |command|
      bash_completion "completions/bash/#{command}"
      zsh_completion "completions/zsh/_#{command}"
      fish_completion "completions/fish/#{command}.fish"
    end
    pwsh_completion "completions/powershell/_svg.ps1"
  end

  preflight_steps do
    on_macos do
      run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{staged_path}}"]
    end
  end

  caveats <<~EOS if completions_available
    Load the PowerShell completions from your profile:
      . (Join-Path (brew --prefix) 'share/pwsh/completions/_svg.ps1')
  EOS

  zap :not_required
end
