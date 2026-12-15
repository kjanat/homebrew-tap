# frozen_string_literal: true

cask "rshellcheck" do
  arch arm: "aarch64", intel: "x86_64"

  on_macos do
    on_arm do
      version "2.0.0"
      sha256 "55939f1db700091635aa1fe0c50587191ae15e8bba79b099eea036b3ea255eea"
      url "https://github.com/kjanat/shellcheck-rs/releases/download/rshellcheck-v#{version}/rshellcheck-#{version}-aarch64-apple-darwin.tar.gz"
    end
    on_intel do
      version "2.0.0"
      sha256 "b2081ebc74de9e0a976693cef2953d7c5c70fcb4677e103147892f21531167d8"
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
      version "2.0.0"
      sha256 "4f1e650f5ee8a2ec0d75a4357b32f6fe1305891f1a4f38e3cb524f31b6c1c5d7"
      url "https://github.com/kjanat/shellcheck-rs/releases/download/rshellcheck-v#{version}/rshellcheck-#{version}-aarch64-unknown-linux-musl.tar.gz"
    end
    on_intel do
      version "2.0.0"
      sha256 "f3670e92d644319f10f18e9524cf77abc35d0d2a74f018f9cb00f40393792b93"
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
