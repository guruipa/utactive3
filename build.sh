#!/bin/bash
# Wrapper build mengikuti pola port UBports resmi:
# build-tools di-clone ke ./build lalu dijalankan. Hasil di ./images/.
set -xe

[ -d build ] || git clone https://gitlab.com/ubports/community-ports/halium-generic-adaptation-build-tools build

# Fragmen config Halium (dari configs/ repo ini) harus ikut masuk ke
# arch/arm64/configs/ di kernel tree; build-tools tidak menyalinnya otomatis.
if [ -d kernel ] && [ -f configs/halium.config ]; then
    cp -f configs/halium.config kernel/arch/arm64/configs/halium.config || true
fi

./build/build.sh "$@"
