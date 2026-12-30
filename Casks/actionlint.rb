# frozen_string_literal: true

cask "actionlint" do
  on_macos do
    on_arm do
      version "1.17.1"
      sha256 "c19eed4942963cf37dd058dd5ad3871ad2c655062234de539cabc8405ad27342"
      url "https://github.com/kjanat/actionlint/releases/download/v#{version}/actionlint_#{version}_darwin_arm64.tar.gz"
    end
    on_intel do
      version "1.17.1"
      sha256 "5f7c36a84ba0a1dabfa3f7c50e784db610dba459c9ed4a84d388aa8fc74263c7"
      url "https://github.com/kjanat/actionlint/releases/download/v#{version}/actionlint_#{version}_darwin_amd64.tar.gz"
    end
  end
  on_linux do
    on_arm do
      version "1.17.1"
      sha256 "81fa498f30f5dfadcc87fff0ff073281703fc56e9b50bc523b415c69aef0cccc"
      url "https://github.com/kjanat/actionlint/releases/download/v#{version}/actionlint_#{version}_linux_arm64.tar.gz"
    end
    on_intel do
      version "1.17.1"
      sha256 "6bfe0f49f0e108b9b23732baf7de63bfa4d89174fa40f9cb98feb9676df3318f"
      url "https://github.com/kjanat/actionlint/releases/download/v#{version}/actionlint_#{version}_linux_amd64.tar.gz"
    end
  end

  name "actionlint"
  desc "Static checker for GitHub Actions workflow files"
  homepage "https://actionlint.kjanat.dev/"

  livecheck do
    url :url
    strategy :github_latest
  end

  binary "actionlint"
  manpage "man/actionlint.1"
  generate_completions_from_executable "actionlint", "-completion",
                                       base_name: "actionlint",
                                       shells:    [:bash, :zsh, :fish, :pwsh]

  preflight_steps do
    mkdir_p "etc/bash_completion.d", base: :homebrew_prefix
    mkdir_p "share/zsh/site-functions", base: :homebrew_prefix
    mkdir_p "share/fish/vendor_completions.d", base: :homebrew_prefix
    mkdir_p "share/pwsh/completions", base: :homebrew_prefix
    on_macos do
      run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{staged_path}}/actionlint"]
    end
  end

  zap :not_required
end
