class Silo < Formula
  desc "Single-binary file sync server with per-library end-to-end encryption"
  homepage "https://silodrive.io"
  version "0.17.0"
  license "AGPL-3.0-only"

  on_macos do
    on_arm do
      url "https://silodrive.io/alpha/download/silo/silo-v0.17.0-darwin-arm64.tar.gz"
      sha256 "a650095d20d4ea595562fca40250d09bf0b24d8714dd0a12cc220662ac3e3f34"
    end
    on_intel do
      url "https://silodrive.io/alpha/download/silo/silo-v0.17.0-darwin-amd64.tar.gz"
      sha256 "23e5d1a02b3b71700263221fbb141c62a4c909574bb6d63406275adc099643d4"
    end
  end

  on_linux do
    on_arm do
      url "https://silodrive.io/alpha/download/silo/silo-v0.17.0-linux-arm64.tar.gz"
      sha256 "be93d01397c4aeeb5c11153b501d44e2c87d8b69aa75dace03f2bc49c6de2c9a"
    end
    on_intel do
      url "https://silodrive.io/alpha/download/silo/silo-v0.17.0-linux-amd64.tar.gz"
      sha256 "1ab6fa4b9c6f281a0d06fc2f5180ea1c0e52abe0bf9b2fd5fe1e7df9f03d7331"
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
