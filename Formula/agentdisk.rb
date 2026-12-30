class Agentdisk < Formula
  desc "Disk cleanup for AI coding agents, with undo"
  homepage "https://github.com/laaielichter/Agentdisk"
  version "0.6.0"
  license "MIT"

  on_mac do
    if Hardware::CPU.arm?
      url "https://github.com/laaielichter/Agentdisk/releases/download/v0.6.0/agentdisk-v0.6.0-aarch64-apple-darwin.tar.gz"
      sha256 "80459d67fdb22f127504e9e9752d988cb857fce374f7d2efe5fceb508cc91bcf"
    else
      url "https://github.com/laaielichter/Agentdisk/releases/download/v0.6.0/agentdisk-v0.6.0-x86_64-apple-darwin.tar.gz"
      sha256 "03cbc14c1711d43c09abe3810ccf90b159aa95868ea7496bd219e38b3efbf877"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/laaielichter/Agentdisk/releases/download/v0.6.0/agentdisk-v0.6.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "95c827f2a3f756bd02485487d1e0eaecd11065f7b45e7de91bf6ce8bf30390c6"
    else
      url "https://github.com/laaielichter/Agentdisk/releases/download/v0.6.0/agentdisk-v0.6.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "986490f8faccfcb51488c0c6af703ceb4d35599c48a93502dd1ee3122b200b6a"
    end
  end

  def install
    bin.install Dir["**/agentdisk"].first
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/agentdisk --version")
  end
end
