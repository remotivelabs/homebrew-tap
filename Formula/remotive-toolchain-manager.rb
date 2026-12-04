# Template for the Homebrew formula published to remotivelabs/homebrew-tap.
# The `publish-homebrew` job in .github/workflows/TOOLCHAIN-MANAGER_release.yaml
# renders this by substituting the @@TOKENS@@ below and pushes the result to
# homebrew-tap/Formula/remotive-toolchain-manager.rb.
#
#   0.1.1       Toolchain Manager version, e.g. 0.0.16
#   beamy-public-releases        public GCS bucket name (vars.RELEASE_BUCKET)
#   ea5dd55f116307e73c104b0061aaac38f309eeec8e5e3022d84b2561f1893d16     sha256 of the arm64-darwin archive
#
# The archive holds the Toolchain Manager (one signed, static binary), and no man
# page: `remotive toolchain --manual` is its manual. The RemotiveCLI versions it runs
# are downloaded by it, not by Homebrew.
class RemotiveToolchainManager < Formula
  desc "Installs and runs the RemotiveCLI version a workspace asks for"
  homepage "https://github.com/remotivelabs/remotivelabs-cli"
  # version is scanned from the URL (0.1.1) — do not set it explicitly.
  license :cannot_represent # proprietary — see LICENSE

  # RemotiveCLI also installs `remotive`: only one of the two can be installed
  conflicts_with "remotivelabs/tap/remotivelabs-cli", because: "both install the remotive command"

  # Apple Silicon (arm64) only, as RemotiveCLI
  on_macos do
    on_arm do
      url "https://storage.googleapis.com/beamy-public-releases/remotive-toolchain-manager/0.1.1/remotive-toolchain-manager-0.1.1-arm64-darwin.tar.gz"
      sha256 "ea5dd55f116307e73c104b0061aaac38f309eeec8e5e3022d84b2561f1893d16"
    end
  end

  def install
    # Homebrew strips the archive's single top-level dir (remotive-toolchain-manager/)
    bin.install "remotive"
  end

  def caveats
    <<~EOS
      `remotive` installs the RemotiveCLI version it runs on first use.
      Update RemotiveCLI and the rest of the toolchain with:  remotive toolchain update
    EOS
  end

  test do
    assert_match "Toolchain Manager", shell_output("#{bin}/remotive toolchain --version")
    assert_match "WHICH VERSION RUNS", shell_output("#{bin}/remotive toolchain --manual")
  end
end
