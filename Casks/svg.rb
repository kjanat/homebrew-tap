# frozen_string_literal: true

cask "svg" do
  on_macos do
    on_arm do
      version "0.8.0"
      sha256 "921f731b842d5c330106fa8fd6106cdd84772e0e14599c471bec3b780a8b7354"
      url "https://github.com/kjanat/svg/releases/download/v#{version}/svg-v#{version}-aarch64-apple-darwin.tar.gz"
    end
    on_intel do
      version "0.8.0"
      sha256 "136e66a10034ebfa800a88a3c48776d5fa862849b62c51ab9545f8cd67c6c2b3"
      url "https://github.com/kjanat/svg/releases/download/v#{version}/svg-v#{version}-x86_64-apple-darwin.tar.gz"
    end
  end
  on_linux do
    on_arm do
      version "0.8.0"
      sha256 "1686a0372b84ea34235ea7d7696871d629750332f47ef0844d12d9098ac89209"
      url "https://github.com/kjanat/svg/releases/download/v#{version}/svg-v#{version}-aarch64-unknown-linux-musl.tar.gz"
    end
    on_intel do
      version "0.8.0"
      sha256 "0b393af0003213f469f7360a1b6f6f67829ecaeb0779472183e36168226ffd3b"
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
