# frozen_string_literal: true

cask "rshellcheck" do
  arch arm: "aarch64", intel: "x86_64"

  on_macos do
    on_arm do
      version "3.1.0"
      sha256 "f1832e065dca3cb87f4f66826215a395bbef731c802263066467d5bf02550d47"
      url "https://github.com/kjanat/shellcheck-rs/releases/download/rshellcheck-v#{version}/rshellcheck-#{version}-aarch64-apple-darwin.tar.gz"
    end
    on_intel do
      version "3.1.0"
      sha256 "63845a901a2db0cbf930e4659dab04b5b770ca844ecbaa06c55e1b42e62f57d5"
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
      version "3.1.0"
      sha256 "e6ce01a075321b68d9f88a6ef5e14b90bbac9537f98dfc648f2952f4769f3536"
      url "https://github.com/kjanat/shellcheck-rs/releases/download/rshellcheck-v#{version}/rshellcheck-#{version}-aarch64-unknown-linux-musl.tar.gz"
    end
    on_intel do
      version "3.1.0"
      sha256 "53a1431c8a611169970a9fed602b6538be1d57442d0d15fd3c720ce29b10890f"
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
