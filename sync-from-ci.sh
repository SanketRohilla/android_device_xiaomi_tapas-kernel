#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 TeamRemixReborn
# SPDX-License-Identifier: Apache-2.0
set -euo pipefail

if [ "$#" -lt 1 ]; then
  echo "Usage: $0 <ci-output-or-build-all-ci-dir> [kernel-repo-dir]" >&2
  exit 1
fi

SRC_DIR="$(cd "$1" && pwd)"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KERNEL_REPO="${2:-}"

# Locate Image (either flat CI output dir or build_all_ci.sh WS_ROOT)
if [ -f "$SRC_DIR/Image" ]; then
  IMG_SRC="$SRC_DIR/Image"
elif [ -f "$SRC_DIR/out-gki/arch/arm64/boot/Image" ]; then
  IMG_SRC="$SRC_DIR/out-gki/arch/arm64/boot/Image"
else
  echo "ERROR: Could not find Image in $SRC_DIR" >&2
  exit 1
fi

# Locate stage1_modules.tar.gz
if [ -f "$SRC_DIR/stage1_modules.tar.gz" ]; then
  S1_TAR="$SRC_DIR/stage1_modules.tar.gz"
else
  echo "ERROR: Could not find stage1_modules.tar.gz in $SRC_DIR" >&2
  exit 1
fi

# Locate vendor_dlkm erofs image (vdlkm_tapas.img or vendor_dlkm_*.img)
VDLKM_IMG=""
if [ -f "$SRC_DIR/vdlkm_tapas.img" ]; then
  VDLKM_IMG="$SRC_DIR/vdlkm_tapas.img"
else
  VDLKM_IMG="$(find "$SRC_DIR" -maxdepth 1 -name 'vendor_dlkm*.img' -type f | head -n 1 || true)"
fi
if [ -z "$VDLKM_IMG" ] || [ ! -f "$VDLKM_IMG" ]; then
  echo "ERROR: Could not find vdlkm_tapas.img or vendor_dlkm*.img in $SRC_DIR" >&2
  exit 1
fi

command -v fsck.erofs >/dev/null 2>&1 || { echo "ERROR: fsck.erofs is required" >&2; exit 1; }

TMP_WORK="$(mktemp -d)"
trap 'rm -rf "$TMP_WORK"' EXIT
mkdir -p "$TMP_WORK/s1" "$TMP_WORK/s2"

tar -xzf "$S1_TAR" -C "$TMP_WORK/s1"
fsck.erofs --extract="$TMP_WORK/s2" "$VDLKM_IMG"

cp -f "$IMG_SRC" "$SCRIPT_DIR/Image"
if [ -f "$SRC_DIR/dtbo.img" ]; then
  cp -f "$SRC_DIR/dtbo.img" "$SCRIPT_DIR/dtbo.img"
fi
if [ -f "$SRC_DIR/dtb.img" ]; then
  cp -f "$SRC_DIR/dtb.img" "$SCRIPT_DIR/dtb.img"
fi

rm -rf "$SCRIPT_DIR/modules/stage1" "$SCRIPT_DIR/modules/stage2"
mkdir -p "$SCRIPT_DIR/modules/stage1" "$SCRIPT_DIR/modules/stage2"

cp -f "$TMP_WORK/s1"/*.ko "$SCRIPT_DIR/modules/stage1/"
cp -f "$TMP_WORK/s1/modules.load" "$SCRIPT_DIR/modules/stage1/modules.load"
cp -f "$TMP_WORK/s1/modules.load.recovery" "$SCRIPT_DIR/modules/stage1/modules.load.recovery"

cp -f "$TMP_WORK/s2/lib/modules"/*.ko "$SCRIPT_DIR/modules/stage2/"
cp -f "$TMP_WORK/s2/lib/modules/modules.load" "$SCRIPT_DIR/modules/stage2/modules.load"

if [ -n "$KERNEL_REPO" ] && [ -f "$KERNEL_REPO/ci/assets/modules.blocklist" ]; then
  awk '!seen[$0]++ || /^#/' "$KERNEL_REPO/ci/assets/modules.blocklist" > "$SCRIPT_DIR/modules/stage2/modules.blocklist"
elif [ -f "$TMP_WORK/s2/lib/modules/modules.blocklist" ]; then
  awk '!seen[$0]++ || /^#/' "$TMP_WORK/s2/lib/modules/modules.blocklist" > "$SCRIPT_DIR/modules/stage2/modules.blocklist"
fi

echo "Synced kernel prebuilts from $SRC_DIR:"
echo "  stage1 .ko: $(find "$SCRIPT_DIR/modules/stage1" -name '*.ko' | wc -l)"
echo "  stage2 .ko: $(find "$SCRIPT_DIR/modules/stage2" -name '*.ko' | wc -l)"
sha256sum "$SCRIPT_DIR/Image" "$SCRIPT_DIR/dtb.img" "$SCRIPT_DIR/dtbo.img"
