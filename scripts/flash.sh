#!/bin/bash
# Flash images/ ke SM-T575 via Heimdall (Download Mode).
#
# KEAMANAN: script ini DRY-RUN secara default — hanya mencetak perintah.
# Jalankan dengan --execute HANYA setelah:
#   1) backup firmware stock + partisi EFS selesai (docs/PORTING.md langkah 0)
#   2) `heimdall print-pit` sudah dikonfirmasi cocok dengan nama partisi di bawah
#   3) tablet dalam Download Mode dan terdeteksi (`heimdall detect`)
set -uo pipefail

EXECUTE=0
[ "${1:-}" = "--execute" ] && EXECUTE=1

for img in images/boot.img images/rootfs.img; do
    [ -f "$img" ] || { echo "Tidak ada $img — build dulu dengan ./build.sh" >&2; exit 1; }
done
command -v heimdall >/dev/null || { echo "heimdall belum terpasang (lihat scripts/setup-host.sh)" >&2; exit 1; }

run() {
    echo "+ $*"
    [ "$EXECUTE" = 1 ] && "$@"
}

echo "Mode: $([ "$EXECUTE" = 1 ] && echo EXECUTE || echo 'DRY-RUN (cetak saja)')"
echo "Pastikan tablet di Download Mode, lalu per perintah (1 flash = 1 sesi):"
run heimdall flash --BOOT images/boot.img --no-reboot
echo "# reboot ke Download Mode lagi (Volume Bawah + Daya, lalu kombinasi Download Mode)"
run heimdall flash --DATA images/rootfs.img --no-reboot
echo "# reboot normal: tahan Volume Bawah + Daya sampai logo muncul"
