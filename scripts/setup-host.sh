#!/bin/bash
# Dependensi host untuk build (Ubuntu/Pop!_OS 24.04).
# Daftar mengikuti panduan UBports "Setting up the build environment".
set -xe

sudo apt update
sudo apt install -y \
    bc bison build-essential ca-certificates cpio curl flex git kmod \
    libssl-dev libtinfo5 unzip wget xz-utils img2simg jq \
    python3 python3-pip heimdall-flash || \
sudo apt install -y \
    bc bison build-essential ca-certificates cpio curl flex git kmod \
    libssl-dev libtinfo5 unzip wget xz-utils img2simg jq \
    python3 python3-pip

# Kernel Samsung 4.9 lama kadang memanggil python2 di script build-nya.
if ! command -v python2 >/dev/null && ! apt-cache show python2 >/dev/null 2>&1; then
    echo "PERINGATAN: python2 tidak tersedia di repo distro ini." >&2
    echo "Bila build kernel gagal di script python, siapkan python2 manual" >&2
    echo "(mis. dari repo Ubuntu 22.04 / build dari source) sebelum lanjut." >&2
fi

echo "Setup selesai. Lanjut: ./build.sh"
