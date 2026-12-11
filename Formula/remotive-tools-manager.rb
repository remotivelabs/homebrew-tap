# Template for the Homebrew formula published to remotivelabs/homebrew-tap.
# The `publish-homebrew` job in .github/workflows/TOOLS-MANAGER_release.yaml
# renders this by substituting the @@TOKENS@@ below and pushes the result to
# homebrew-tap/Formula/remotive-tools-manager.rb.
#
#   0.1.5       Tools Manager version, e.g. 0.0.16
#   beamy-public-releases        public GCS bucket name (vars.RELEASE_BUCKET)
#   0d24d0fa0ef25f846a1c01b7514d087fa162b2a61f06623ace97b50a74bcba0f     sha256 of the arm64-darwin archive
#
# The archive holds the Tools Manager (one signed, static binary), and no man
# page: `remotive tools --manual` is its manual. The RemotiveCLI versions it runs
# are downloaded by it, not by Homebrew.
class RemotiveToolsManager < Formula
  desc "Installs and runs the RemotiveCLI version a workspace asks for"
  homepage "https://github.com/remotivelabs/remotivelabs-cli"
  # version is scanned from the URL (0.1.5) — do not set it explicitly.
  license :cannot_represent # proprietary — see LICENSE

  # RemotiveCLI also installs `remotive`: only one of the two can be installed
  conflicts_with "remotivelabs/tap/remotivelabs-cli", because: "both install the remotive command"
  # And so did this formula under its former name
  conflicts_with "remotivelabs/tap/remotive-toolchain-manager", because: "it is this formula under its former name"

  # Apple Silicon (arm64) only, as RemotiveCLI
  on_macos do
    on_arm do
      url "https://storage.googleapis.com/beamy-public-releases/remotive-tools-manager/0.1.5/remotive-tools-manager-0.1.5-arm64-darwin.tar.gz"
      sha256 "0d24d0fa0ef25f846a1c01b7514d087fa162b2a61f06623ace97b50a74bcba0f"
    end
  end

  def install
    # Homebrew strips the archive's single top-level dir (remotive-tools-manager/)
    bin.install "remotive"
  end

  def caveats
    <<~EOS
      `remotive` installs the RemotiveCLI version it runs on first use.
      Update RemotiveCLI and the rest of the tools with:  remotive tools update
    EOS
  end

  test do
    assert_match "Tools Manager", shell_output("#{bin}/remotive tools --version")
    assert_match "WHICH VERSION RUNS", shell_output("#{bin}/remotive tools --manual")
  end
end
