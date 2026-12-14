#!/bin/bash
# Ekstrak dt.img (file .dtb di header boot image) dari boot.img stock Samsung.
# Menghasilkan ./gtactive3.dtb yang dirujuk deviceinfo_bootimg_prebuilt_dt.
#
# Pakai: ./scripts/extract-stock-dtb.sh /path/ke/boot.img
set -euo pipefail

BOOTIMG="${1:-}"
[ -n "$BOOTIMG" ] && [ -f "$BOOTIMG" ] || {
    echo "Pakai: $0 <path boot.img stock>" >&2; exit 1; }

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# unpack_bootimg.py adalah tool resmi AOSP (mkbootimg).
if ! command -v unpack_bootimg.py >/dev/null; then
    curl -fsSL -o "$WORK/unpack_bootimg.py" \
        https://android.googlesource.com/platform/system/tools/mkbootimg/+/refs/heads/main/unpack_bootimg.py?format=TEXT | base64 -d > "$WORK/unpack_bootimg.py" || \
    curl -fsSL -o "$WORK/unpack_bootimg.py" \
        https://raw.githubusercontent.com/aosp-mirror/platform_system_tools_mkbootimg/main/unpack_bootimg.py
fi

python3 "$WORK/unpack_bootimg.py" --boot_img "$BOOTIMG" --out "$WORK/out" >/dev/null

# Header v2 menyimpan dtb sebagai file terpisah hasil unpack.
DTB="$(find "$WORK/out" -name '*.dtb' -size +10k | head -n1)"
[ -n "$DTB" ] || { echo "dtb tidak ditemukan di hasil unpack — periksa versi header boot.img stock." >&2; exit 1; }

cp -f "$DTB" ./gtactive3.dtb
echo "Berhasil: ./gtactive3.dtb ($(stat -c%s ./gtactive3.dtb) byte)"
echo " commit file ini ke repo (sengaja di-ignore pola umum *.dtb — pakai git add -f bila perlu)."
