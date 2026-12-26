# frozen_string_literal: true

cask "kprint" do
  on_macos do
    on_arm do
      version "0.72.0"
      sha256 "eb60e4310e66844ad73003778d4822e91aa2c37dd5d48776154624979dbdb20c"
      url "https://github.com/kjanat/kprint/releases/download/#{version}/kprint-aarch64-apple-darwin.zip"
    end
    on_intel do
      version "0.72.0"
      sha256 "6027a14e802e43e40e91548e959e00e000c1311dd0caa7b466031e42264d6f45"
      url "https://github.com/kjanat/kprint/releases/download/#{version}/kprint-x86_64-apple-darwin.zip"
    end
  end
  on_linux do
    on_arm do
      version "0.72.0"
      sha256 "d985e9e1e72358e0dffd69c605b0357d22fbfd884b8de5ec68eeec42d2284405"
      url "https://github.com/kjanat/kprint/releases/download/#{version}/kprint-aarch64-unknown-linux-musl.zip"
    end
    on_intel do
      version "0.72.0"
      sha256 "7a1825fbbbe9ff7ef50009320eaa104dcf737d6a8eb75b59c3abfd138ea09d89"
      url "https://github.com/kjanat/kprint/releases/download/#{version}/kprint-x86_64-unknown-linux-musl.zip"
    end
  end

  name "kprint"
  desc "Extensible code formatter and formatting language server"
  homepage "https://github.com/kjanat/kprint"

  livecheck do
    url :url
    strategy :github_latest
  end

  binary "kprint"
  generate_completions_from_executable "kprint", "completions",
                                       base_name: "kprint",
                                       shells:    [:bash, :zsh, :fish, :pwsh]

  preflight_steps do
    mkdir_p "etc/bash_completion.d", base: :homebrew_prefix
    mkdir_p "share/zsh/site-functions", base: :homebrew_prefix
    mkdir_p "share/fish/vendor_completions.d", base: :homebrew_prefix
    mkdir_p "share/pwsh/completions", base: :homebrew_prefix
    on_macos do
      run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{staged_path}}"]
    end
  end

  zap :not_required
end
