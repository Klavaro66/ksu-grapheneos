#!/usr/bin/env bash
set -euo pipefail

# Patch an official GrapheneOS OTA zip with compiled KernelSU-Next + SUSFS kernel images using avbroot.
# UNTESTED ON LOCKED-BOOTLOADER HARDWARE (CLI-verified against avbroot v3.41.1).
# Always keep OEM Unlocking enabled in Developer Options before locking your bootloader.

if [ $# -lt 1 ]; then
  echo "Usage: $0 <official-grapheneos-ota.zip> [output-signed-ota.zip] [key-dir]" >&2
  exit 1
fi

DIR="$(cd "$(dirname "$0")" && pwd)"
OTA_ZIP="$1"
OUT_ZIP="${2:-$DIR/$(basename "${OTA_ZIP%.zip}")-ksu-susfs-signed.zip}"
KEY_DIR="${3:-$DIR/avbroot-keys}"

test -f "$OTA_ZIP" || { echo "Official OTA zip not found: $OTA_ZIP" >&2; exit 1; }

AVBROOT="$(command -v avbroot || true)"
if [ -z "$AVBROOT" ] && [ -x "$DIR/avbroot" ]; then
  AVBROOT="$DIR/avbroot"
fi
if [ -z "$AVBROOT" ]; then
  echo "avbroot not found in PATH or $DIR. Download v3.41.1 from https://github.com/chenxiaolong/avbroot/releases/tag/v3.41.1" >&2
  exit 1
fi

mkdir -p "$KEY_DIR"
AVB_KEY="$KEY_DIR/avb.key"
OTA_KEY="$KEY_DIR/ota.key"
OTA_CRT="$KEY_DIR/ota.crt"
AVB_PKMD="$KEY_DIR/avb_pkmd.bin"

if [ ! -f "$AVB_KEY" ]; then
  echo "Generating new RSA-4096 AVB key: $AVB_KEY"
  "$AVBROOT" key generate-key -t rsa4096 -o "$AVB_KEY"
fi
if [ ! -f "$AVB_PKMD" ]; then
  echo "Exporting AVB public key: $AVB_PKMD"
  "$AVBROOT" key encode-avb -k "$AVB_KEY" -o "$AVB_PKMD"
fi
if [ ! -f "$OTA_KEY" ]; then
  echo "Generating new RSA-4096 OTA key: $OTA_KEY"
  "$AVBROOT" key generate-key -t rsa4096 -o "$OTA_KEY"
fi
if [ ! -f "$OTA_CRT" ]; then
  echo "Generating OTA certificate: $OTA_CRT"
  "$AVBROOT" key generate-cert -k "$OTA_KEY" -o "$OTA_CRT"
fi

ARGS=(
  ota patch
  --input "$OTA_ZIP"
  --output "$OUT_ZIP"
  --rootless
  --key-avb "$AVB_KEY"
  --key-ota "$OTA_KEY"
  --cert-ota "$OTA_CRT"
)

REPLACED=()
for p in boot dtbo vendor_kernel_boot system_dlkm vendor_dlkm; do
  if [ -f "$DIR/$p.img" ]; then
    ARGS+=(--replace "$p" "$DIR/$p.img")
    REPLACED+=("$p")
  fi
done

[ "${#REPLACED[@]}" -gt 0 ] || { echo "No kernel .img files found in $DIR." >&2; exit 1; }

echo "Patching OTA with partitions: ${REPLACED[*]}"
"$AVBROOT" "${ARGS[@]}"

echo "Verifying patched OTA signatures..."
"$AVBROOT" ota verify --input "$OUT_ZIP" --public-key-avb "$AVB_PKMD" --cert-ota "$OTA_CRT"

echo ""
echo "SUCCESS! Signed OTA ready:"
echo "  OTA zip : $OUT_ZIP"
echo "  AVB key : $AVB_PKMD"
echo "Next steps:"
echo "  1. Sideload $OUT_ZIP in Recovery (adb sideload ...)"
echo "  2. On first locked setup only: fastboot flash avb_custom_key $AVB_PKMD"
echo "  3. Keep OEM Unlocking enabled as a safety net."
