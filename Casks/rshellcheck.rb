# frozen_string_literal: true

cask "rshellcheck" do
  arch arm: "aarch64", intel: "x86_64"

  on_macos do
    on_arm do
      version "3.0.0"
      sha256 "9cc5bbf93d5c1137d9ffbbd50cf1a8d7e8a85ec1d83ba55a053755a75924b53b"
      url "https://github.com/kjanat/shellcheck-rs/releases/download/rshellcheck-v#{version}/rshellcheck-#{version}-aarch64-apple-darwin.tar.gz"
    end
    on_intel do
      version "3.0.0"
      sha256 "ec0790bc66239f14268738d2144851ea183cac3b9dbff164d00698664e6ecc57"
      url "https://github.com/kjanat/shellcheck-rs/releases/download/rshellcheck-v#{version}/rshellcheck-#{version}-x86_64-apple-darwin.tar.gz"
    end

    executable = "rshellcheck-#{version}-#{arch}-apple-darwin/rshellcheck"
    binary executable
    # 2.0.0 renamed `--generate-completions SHELL` to `--completions[=SHELL]`.
    completion_flag = if Gem::Version.new(version) >= Gem::Version.new("2.0.0")
      "--completions"
    else
      "--generate-completions"
    end
    generate_completions_from_executable executable, completion_flag,
                                         shells: [:bash, :zsh, :fish, :pwsh]
  end
  on_linux do
    on_arm do
      version "3.0.0"
      sha256 "df5b2f1d5b23742d4ad8138fcec219a92e0bec4da831e76137cf8ce6bec3b429"
      url "https://github.com/kjanat/shellcheck-rs/releases/download/rshellcheck-v#{version}/rshellcheck-#{version}-aarch64-unknown-linux-musl.tar.gz"
    end
    on_intel do
      version "3.0.0"
      sha256 "f1ecffa1438a01b906d1db355a4ba05a56a50a32c0f8922c5dcae4003ecb4884"
      url "https://github.com/kjanat/shellcheck-rs/releases/download/rshellcheck-v#{version}/rshellcheck-#{version}-x86_64-unknown-linux-musl.tar.gz"
    end

    executable = "rshellcheck-#{version}-#{arch}-unknown-linux-musl/rshellcheck"
    binary executable
    # 2.0.0 renamed `--generate-completions SHELL` to `--completions[=SHELL]`.
    completion_flag = if Gem::Version.new(version) >= Gem::Version.new("2.0.0")
      "--completions"
    else
      "--generate-completions"
    end
    generate_completions_from_executable executable, completion_flag,
                                         shells: [:bash, :zsh, :fish, :pwsh]
  end

  name "rshellcheck"
  desc "Rust port of the ShellCheck shell script analyzer"
  homepage "https://github.com/kjanat/shellcheck-rs"

  livecheck do
    url :url
    regex(/^rshellcheck-v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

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
