#!/bin/sh
# Update packaging manifests to a published release from its SHA256SUMS.txt.
set -eu

version="${1:-}"
version="${version#v}"
case "$version" in
  '' | *[!0-9A-Za-z.-]*)
    echo "usage: $0 <version>" >&2
    exit 1
    ;;
esac

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
base="https://github.com/laaielichter/Agentdisk"
sums_url="$base/releases/download/v$version/SHA256SUMS.txt"
sums=$(mktemp)
trap 'rm -f "$sums"' EXIT HUP INT TERM

if command -v curl >/dev/null 2>&1; then
  curl -fsSL "$sums_url" -o "$sums"
elif command -v wget >/dev/null 2>&1; then
  wget -qO "$sums" "$sums_url"
else
  echo "curl or wget is required" >&2
  exit 1
fi

sha() {
  awk -v name="$1" '$2 == name { print $1 }' "$sums"
}

require_sha() {
  value=$(sha "$1")
  if [ -z "$value" ]; then
    echo "missing $1 in $sums_url" >&2
    exit 1
  fi
  printf '%s\n' "$value"
}

if [ -f "$root/Formula/agentdisk.rb" ]; then
  mac_arm=$(require_sha "agentdisk-v$version-aarch64-apple-darwin.tar.gz")
  mac_x64=$(require_sha "agentdisk-v$version-x86_64-apple-darwin.tar.gz")
  linux_arm=$(require_sha "agentdisk-v$version-aarch64-unknown-linux-musl.tar.gz")
  linux_x64=$(require_sha "agentdisk-v$version-x86_64-unknown-linux-musl.tar.gz")
  cat > "$root/Formula/agentdisk.rb" <<EOF
class Agentdisk < Formula
  desc "Disk cleanup for AI coding agents, with undo"
  homepage "$base"
  version "$version"
  license "MIT"

  on_mac do
    if Hardware::CPU.arm?
      url "$base/releases/download/v$version/agentdisk-v$version-aarch64-apple-darwin.tar.gz"
      sha256 "$mac_arm"
    else
      url "$base/releases/download/v$version/agentdisk-v$version-x86_64-apple-darwin.tar.gz"
      sha256 "$mac_x64"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "$base/releases/download/v$version/agentdisk-v$version-aarch64-unknown-linux-musl.tar.gz"
      sha256 "$linux_arm"
    else
      url "$base/releases/download/v$version/agentdisk-v$version-x86_64-unknown-linux-musl.tar.gz"
      sha256 "$linux_x64"
    end
  end

  def install
    bin.install Dir["**/agentdisk"].first
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/agentdisk --version")
  end
end
EOF
fi

if [ -f "$root/packaging/scoop/agentdisk.json" ]; then
  win=$(require_sha "agentdisk-v$version-x86_64-pc-windows-msvc.zip")
  cat > "$root/packaging/scoop/agentdisk.json" <<EOF
{
  "\$schema": "https://raw.githubusercontent.com/ScoopInstaller/Scoop/master/schema.json",
  "version": "$version",
  "description": "Disk cleanup for AI coding agents, with undo.",
  "homepage": "$base",
  "license": "MIT OR Apache-2.0",
  "architecture": {
    "64bit": {
      "url": "$base/releases/download/v$version/agentdisk-v$version-x86_64-pc-windows-msvc.zip",
      "hash": "$win",
      "extract_dir": "agentdisk-v$version-x86_64-pc-windows-msvc"
    }
  },
  "bin": "agentdisk.exe",
  "checkver": {
    "github": "$base"
  },
  "autoupdate": {
    "architecture": {
      "64bit": {
        "url": "$base/releases/download/v\$version/agentdisk-v\$version-x86_64-pc-windows-msvc.zip",
        "extract_dir": "agentdisk-v\$version-x86_64-pc-windows-msvc"
      }
    }
  }
}
EOF
fi

if [ -f "$root/packaging/aur/PKGBUILD" ]; then
  linux_x64=$(require_sha "agentdisk-v$version-x86_64-unknown-linux-musl.tar.gz")
  tmp="$root/packaging/aur/PKGBUILD.tmp"
  awk -v ver="$version" -v sum="$linux_x64" -v base="$base" '
    /^pkgver=/ { print "pkgver=" ver; next }
    /^source=/ { print "source=(\"" base "/releases/download/v" ver "/agentdisk-v" ver "-x86_64-unknown-linux-musl.tar.gz\")"; next }
    /^sha256sums=/ { print "sha256sums=(\"" sum "\")"; next }
    { print }
  ' "$root/packaging/aur/PKGBUILD" > "$tmp"
  mv "$tmp" "$root/packaging/aur/PKGBUILD"
fi

echo "Updated packaging files for $version"
