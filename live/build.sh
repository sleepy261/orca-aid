#!/bin/bash
# 构建 orca-aid 急救盘（Debian 13 live）。
# 需要：live-build、root 权限、能联网。
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
BUILD_DIR=${BUILD_DIR:-/tmp/orca-aid-build}

if ! command -v lb >/dev/null 2>&1; then
  echo "需要 live-build：apt-get install -y live-build" >&2
  exit 1
fi

rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"

lb config \
  --distribution trixie \
  --architectures amd64 \
  --binary-images iso-hybrid \
  --bootappend-live "boot=live components quiet" \
  --debian-installer none \
  --linux-flavours amd64 \
  --iso-application "orca-aid" \
  --iso-publisher "orca-aid" \
  --iso-volume "ORCA-AID" \
  --memtest none \
  --apt-recommends false \
  --checksums sha256

cp -a "$HERE/config/." config/
lb build
