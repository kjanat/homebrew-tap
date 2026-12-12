# frozen_string_literal: true

cask "svg" do
  on_macos do
    on_arm do
      version "0.7.0"
      sha256 "ca82e664e9c7c9199663d0780363a038205b48802abe4f73b1dbc8c67fdd684c"
      url "https://github.com/kjanat/svg/releases/download/v#{version}/svg-v#{version}-aarch64-apple-darwin.tar.gz"
    end
    on_intel do
      version "0.7.0"
      sha256 "1e5c06ab824219bcff40967b126eee00e920d3730a1ca765dd5e0e905d9a1fdb"
      url "https://github.com/kjanat/svg/releases/download/v#{version}/svg-v#{version}-x86_64-apple-darwin.tar.gz"
    end
  end
  on_linux do
    on_arm do
      version "0.7.0"
      sha256 "a4769b0fed804d95d4d5982895bfdb841d56037df7ce95f958b7a3ecb299ce48"
      url "https://github.com/kjanat/svg/releases/download/v#{version}/svg-v#{version}-aarch64-unknown-linux-musl.tar.gz"
    end
    on_intel do
      version "0.7.0"
      sha256 "6901f716e3f21888f5d15c8c8b76c96d595ada839efa970f9064d7b84d25258d"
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
