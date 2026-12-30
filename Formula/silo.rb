class Silo < Formula
  desc "Single-binary file sync server with per-library end-to-end encryption"
  homepage "https://silodrive.io"
  version "0.18.0"
  license "AGPL-3.0-only"

  on_macos do
    on_arm do
      url "https://silodrive.io/alpha/download/silo/silo-v0.18.0-darwin-arm64.tar.gz"
      sha256 "9bd661a4dfd92674acfc7c6acbfc85f1bfb2d6b888fe669d604ec6fcf52005fc"
    end
    on_intel do
      url "https://silodrive.io/alpha/download/silo/silo-v0.18.0-darwin-amd64.tar.gz"
      sha256 "9f9f5d346b4adbb4b636a6b5d30e55f93b2ed50e95f28a4afc0d47228dea9a9d"
    end
  end

  on_linux do
    on_arm do
      url "https://silodrive.io/alpha/download/silo/silo-v0.18.0-linux-arm64.tar.gz"
      sha256 "e39252168b4d05555cc705ca79d975316c25d47c2e0e7307b872d90969e94a90"
    end
    on_intel do
      url "https://silodrive.io/alpha/download/silo/silo-v0.18.0-linux-amd64.tar.gz"
      sha256 "908fcfedbb19bdd594aa9578051aaaa662ffe95d5479e9938493827fcfa72cd4"
    end
  end

  def install
    bin.install "silo"
    # The crates the binary links, from the tarball (#106). Homebrew keeps
    # its LICENSE.txt and NOTICE in the keg on its own, as metafiles.
    prefix.install "THIRD-PARTY-NOTICES.txt"

    # Which package manager owns this binary. The binary inside the release
    # tarball is the tarball build, stamped InstallMethod=tarball, so without
    # this marker `silo upgrade` would tell a Homebrew user to pipe
    # install.sh into sh -- which writes a second silo to /usr/local/bin,
    # ahead of the Cellar one on PATH. The .deb, the .rpm and the AUR package
    # each write the same file; this is the fourth.
    #
    # silo-upgrade's marker_path (Go's internal/upgrade.MarkerPath before
    # it) reads <prefix>/share/silo/install-method, derived from the
    # binary's own location. That lands here whether the executable's path
    # resolves the symlink (Linux, via /proc/self/exe, giving
    # the Cellar path) or not (macOS, giving #{HOMEBREW_PREFIX}/bin/silo,
    # whose share/silo is the symlink `brew link` made to this one).
    (share/"silo").mkpath
    (share/"silo/install-method").write "homebrew\n"
  end

  test do
    # `silo version` prints the version with no leading v -- normalize_version
    # in crates/silo/src/main.rs strips it -- so asserting "v#{version}" here silently
    # fails for every release. Compare against the bare string.
    assert_equal version.to_s, shell_output("#{bin}/silo version").strip
  end
end
