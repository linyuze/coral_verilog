#!/usr/bin/env bash
# Install the three external check tools used by the CoralNPU lint suite.
# Commands and versions mirror utils/coralnpu.dockerfile in the upstream repo:
#   shellcheck        -> Dockerfile line 57
#   yapf3             -> Dockerfile line 64
#   verible-verilog-* -> Dockerfile lines 91-96
set -euo pipefail

SUDO=""
if [ "$(id -u)" -ne 0 ]; then
  SUDO="sudo"
fi

# 1. apt packages (available on Ubuntu 22.04 jammy and Debian trixie)
$SUDO apt-get update
$SUDO apt-get install -y shellcheck yapf3

# 2. Verible: pinned static build, same version and SHA256 as the upstream Dockerfile
VERIBLE_VERSION="v0.0-4051-g9fdb4057"
VERIBLE_SHA256="f52e5920ef63f70620a6086e09dea8bd778147cd7a9ff827bb7de5d6316b1754"
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT
cd "$TMP_DIR"

curl -fL --retry 2 -o verible.tar.gz \
  "https://github.com/chipsalliance/verible/releases/download/${VERIBLE_VERSION}/verible-${VERIBLE_VERSION}-linux-static-x86_64.tar.gz"
echo "${VERIBLE_SHA256}  verible.tar.gz" | sha256sum --check -

mkdir -p verible
tar -xf verible.tar.gz --strip-components=1 -C verible
$SUDO install verible/bin/verible-verilog-* /usr/local/bin

echo "Installed:"
shellcheck --version | grep -i '^version:'
yapf3 --version
verible-verilog-format --version | head -1
