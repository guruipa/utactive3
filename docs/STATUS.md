# Status port — Tab Active 3 (SM-T575)

Terakhir diperbarui: scaffold awal. Status **belum** dari pengujian device;
semua item dimulai dari `❔ belum diuji` sampai ada bukti boot/log.

## Pipeline

| Tahap | Status | Catatan |
|---|---|---|
| Scaffold repo, `deviceinfo`, CI workflow | ✅ selesai (awal) | Perlu push ke GitHub agar Actions jalan |
| Verifikasi firmware stock (versi Android, `ro.product.device`) | ❔ belum | **TODO pertama** — menentukan `halium_version` |
| `dt.img` dari boot.img stock T575 | ❔ belum | `./scripts/extract-stock-dtb.sh` |
| Kernel stock T575 (opensource.samsung.com) | ❔ belum | Saat ini tree `gtactive3cs`/T577U sebagai basis CI |
| Build kernel di CI | ❔ belum diuji | |
| Build image UT lengkap (`boot.img`+`system.img`) | ❔ belum diuji | |
| Flash via Heimdall & boot pertama | ❔ belum diuji | Butuh iterasi cmdline/console |

## Hardware (target pengujian berurutan)

| Komponen | Harapan awal | Status |
|---|---|---|
| CPU 8-core + DVFS | ✅ dari kernel stock | ❔ |
| Display 1920×1200 + touch | ✅ target boot pertama | ❔ |
| GPU Mali-G72 (hybris) | ⚠️ perlu kartu HAL cocok | ❔ |
| WiFi BCM4375 | ⚠️ firmware blob dari vendor | ❔ |
| Audio speaker/mic/jack | ⚠️ policy android audio | ❔ |
| Kamera 8MP/5MP | ❔ libhybris camera | ❔ |
| Rotasi (sensor hub Cywee?) | ❔ overlay sensor | ❔ |
| microSD | ❔ | ❔ |
| Bluetooth | ⚠️ known issue Makefile Samsung | ❔ |
| S Pen | ❔ tablet Active punya stylus Wacom | ❔ |
| Modem Shannon (LTE/SIM/GPS) | ❌ tahap terakhir, ofono kustom | ❔ |
| Fingerprint | ❌ kemungkinan tidak terjangkau Halium | ❔ |
| NFC | ❔ | ❔ |

## TODO terbuka (urut prioritas)

1. Konfirmasi versi Android stock T575 yang terpasang & sesuaikan
   `deviceinfo_halium_version` + `bootimg_os_*`.
2. Ekstrak `gtactive3.dtb` dari boot.img stock; verifikasi header v2/offsets.
3. Ambil `/proc/config.gz` stock → defconfig T575; ganti defconfig varian AS.
4. Unduh kernel resmi SM-T575; selesaikan inkonsistensi defconfig upstream
   (`..._gtactive3ue_defconfig` vs `..._gtactive3cs_defconfig`).
5. Ukur ukuran partisi SYSTEM dari device; perbaiki `system_partition_size`.
6. Boot pertama → isi overlay DeviceInfo/Mir/Lomiri.
7. Baru kemudian: audio, kamera, BT, S Pen, modem.
