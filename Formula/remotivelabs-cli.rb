# Template for the Homebrew formula published to remotivelabs/homebrew-tap.
# The `publish-homebrew` job in .github/workflows/CLI_release.yaml renders this
# by substituting the @@TOKENS@@ below and pushes the result to
# homebrew-tap/Formula/remotivelabs-cli.rb.
#
#   0.60.0       CLI version, e.g. 0.23.1
#   beamy-public-releases        public GCS bucket name (vars.RELEASE_BUCKET)
#   fefe7c095f353dfb103d273a4229281138e9d2fe12abcdbd6d6512131723731b     sha256 of the arm64-darwin bundle
#
# The bundle ships its own CPython, so the formula has no Python dependency and
# just symlinks the `remotive` wrapper into the Homebrew prefix.
class RemotivelabsCli < Formula
  desc "CLI for operating RemotiveCloud and RemotiveBroker"
  homepage "https://github.com/remotivelabs/remotivelabs-cli"
  # version is scanned from the URL (0.60.0) — do not set it explicitly.
  license :cannot_represent # proprietary — see LICENSE

  # The Remotive Toolchain Manager also installs `remotive`: only one of the two can be installed
  conflicts_with "remotivelabs/tap/remotive-toolchain-manager", because: "both install the remotive command"

  # Apple Silicon (arm64) only — no Intel/x86_64 macOS build is published.
  on_macos do
    on_arm do
      url "https://storage.googleapis.com/beamy-public-releases/remotivelabs-cli/0.60.0/remotivelabs-cli-0.60.0-arm64-darwin.tar.gz"
      sha256 "fefe7c095f353dfb103d273a4229281138e9d2fe12abcdbd6d6512131723731b"
    end
  end

  def install
    # The tarball's single top-level dir (remotivelabs-cli/) is stripped by
    # Homebrew, so the staging dir already holds python/ and the remotive
    # wrapper directly. Install the whole self-contained bundle under libexec.
    libexec.install Dir["*"]
    # Launch via an absolute path rather than symlinking the bundled wrapper:
    # that wrapper derives its dir from $BASH_SOURCE, which would resolve to
    # bin/ (not libexec/) if reached through a Homebrew symlink.
    (bin/"remotive").write <<~SH
      #!/bin/bash
      exec "#{libexec}/python/bin/python" "#{libexec}/python/bin/remotive" "$@"
    SH
    chmod 0755, bin/"remotive"
  end

  test do
    assert_match "remotive", shell_output("#{bin}/remotive --help")
  end
end
