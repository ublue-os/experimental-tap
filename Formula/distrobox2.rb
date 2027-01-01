class Distrobox2 < Formula
  desc "Use any linux distribution inside your terminal. (Release Candidate for v2)"
  homepage "https://github.com/89luca89/distrobox"
  url "https://github.com/89luca89/distrobox/archive/refs/tags/2.0.1.tar.gz"
  sha256 "5ada51420b326985bc16f99a1f3c6bd887a03f20ba203d7cb12d9baca3b8dbff"
  license "GPL-3.0-or-later"
  head "https://github.com/89luca89/distrobox.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
    regex(/^v?(\d+(?:\.\d+)+(?:-rc\.\d+)?)$/i)
  end

  bottle do
    root_url "https://github.com/ublue-os/homebrew-experimental-tap/releases/download/distrobox2-2.0.1"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "a838cab47c0849cbb413cb70cb33aff067dd76b21ec46d00e49d22ce3268d833"
    sha256 cellar: :any,                 x86_64_linux: "bcda3b779210de5a565c0c31ecbb2c939d2ff3923848bb615a35c39f788a4c5a"
  end

  depends_on "go" => :build

  def install
    # Build the distrobox binary
    system "go", "build",
           "-ldflags", "-s -w -X github.com/89luca89/distrobox/pkg/version.Version=#{version}",
           "-o", "distrobox2",
           "./cmd/distrobox"

    bin.install "distrobox2"
  end

  test do
    output = shell_output("#{bin}/distrobox2 --help")
    assert_match version.to_s, output
  end
end
