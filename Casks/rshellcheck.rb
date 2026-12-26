# frozen_string_literal: true

cask "rshellcheck" do
  arch arm: "aarch64", intel: "x86_64"

  on_macos do
    on_arm do
      version "2.1.0"
      sha256 "fd93ad91a2cae57052433709575e920a102d3ebddbba0b5f10cae86d03e0710f"
      url "https://github.com/kjanat/shellcheck-rs/releases/download/rshellcheck-v#{version}/rshellcheck-#{version}-aarch64-apple-darwin.tar.gz"
    end
    on_intel do
      version "2.1.0"
      sha256 "d0ff11c9a478a6ad3a2b19105679969e51a7c4c666e81baef54199fc0ae4beb3"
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
      version "2.1.0"
      sha256 "df9fc73c5756ae2e2c73af57fd6cb2833b141da7583b834826591ccaa0b0b47a"
      url "https://github.com/kjanat/shellcheck-rs/releases/download/rshellcheck-v#{version}/rshellcheck-#{version}-aarch64-unknown-linux-musl.tar.gz"
    end
    on_intel do
      version "2.1.0"
      sha256 "04764cc969f3615af8b4aa1c7f362b054dd7b11bcaf4458bcc5021cf59cf127e"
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
