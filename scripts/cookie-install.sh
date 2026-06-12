#!/usr/bin/env bash

set -euo pipefail

usage() {
  cat <<'EOF'
cookie-install.sh [VERSION]

Installs the Cookie Chain CLI from GitHub releases.

Examples:
  sh -c "$(curl -sSfL https://raw.githubusercontent.com/cookiechain/cookie-cli/main/scripts/cookie-install.sh)"
  sh -c "$(curl -sSfL https://raw.githubusercontent.com/cookiechain/cookie-cli/main/scripts/cookie-install.sh)" v1.0.0
EOF
}

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  usage
  exit 0
fi

version="${1:-latest}"
repo="cookiechain/cookie-cli"

case "$(uname -s)" in
  Darwin) os="apple-darwin" ;;
  Linux) os="unknown-linux-gnu" ;;
  *) echo "Unsupported OS: $(uname -s)" >&2; exit 1 ;;
esac

if [[ "$os" == "apple-darwin" ]] && [[ ! -e /opt/homebrew/opt/libusb/lib/libusb-1.0.0.dylib ]]; then
  if command -v brew >/dev/null 2>&1; then
    echo "Installing Cookie Chain CLI runtime dependency: libusb"
    brew install libusb
  else
    echo "Cookie Chain CLI requires libusb on macOS. Install Homebrew, then run: brew install libusb" >&2
    exit 1
  fi
fi

case "$(uname -m)" in
  arm64|aarch64) arch="aarch64" ;;
  x86_64|amd64) arch="x86_64" ;;
  *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac

target="${arch}-${os}"
if [[ "$version" == "latest" ]]; then
  base_url="https://github.com/${repo}/releases/latest/download"
else
  base_url="https://github.com/${repo}/releases/download/${version}"
fi

tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

curl -fL "${base_url}/cookie-release-${target}.tar.bz2" -o "${tmp_dir}/cookie-release-${target}.tar.bz2"
tar -xjf "${tmp_dir}/cookie-release-${target}.tar.bz2" -C "$tmp_dir"

install_dir="${HOME}/.local/share/cookie/install/active_release"
mkdir -p "$(dirname "$install_dir")"
rm -rf "$install_dir"
mv "${tmp_dir}/cookie-release" "$install_dir"

bin_dir="${HOME}/.local/share/cookie/install/active_release/bin"
case ":${PATH}:" in
  *":${bin_dir}:"*) ;;
  *)
    echo "Cookie Chain CLI installed. Add this to your shell profile:"
    echo "  export PATH=\"${bin_dir}:\$PATH\""
    ;;
esac

echo "Installed Cookie Chain CLI to ${install_dir}"
echo "Run: cookie config get"
