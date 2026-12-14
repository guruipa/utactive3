# Ubuntu Touch untuk Samsung Galaxy Tab Active 3 (SM-T575)

Port **Ubuntu Touch (UBports, metode Halium modern)** untuk
**Samsung Galaxy Tab Active 3 LTE — SM-T575**, codename `gtactive3`.

> Status: **scaffold / tahap persiapan.** Source tree, `deviceinfo`, pipeline
> build CI, dan dokumentasi sudah disiapkan. Belum ada image yang terverifikasi
> boot di device. Lihat [docs/STATUS.md](docs/STATUS.md) untuk checklist jujur
> per komponen, dan [docs/PORTING.md](docs/PORTING.md) untuk langkah demi langkah.

## Ringkasan keputusan

| Keputusan | Pilihan | Alasan |
|---|---|---|
| Varian | **SM-T575 LTE** (`gtactive3`) | Ditentukan porter; modem Shannon = kerja ekstra nanti (ofono) |
| Pendekatan | **Halium + kernel stock Samsung 4.9** | Jalur resmi UBports. UT butuh libhybris/HAL Android; kernel mainline tidak cocok untuk UT |
| Versi Halium | **12** (`deviceinfo_halium_version="12"`) | Vendor stock keluarga ini Android 12 (`lineage-19.1`, build fingerprint A13-patch untuk varian US). **Wajib verifikasi** terhadap firmware T575 yang terpasang — lihat langkah pertama di PORTING.md |
| Build | **GitHub Actions** | PC lokal tidak cukup (30 GB free / 7,4 GB RAM); metode modern UBports mengunduh rootfs prebuilt, jadi kebutuhan disk jauh lebih kecil daripada build AOSP penuh |
| Kernel source awal | `lessthanmuir/android_kernel_samsung_gtactive3cs` branch `lineage-19.1` | Satu-satunya tree kernel keluarga Tab Active 3 yang lengkap di GitHub; platform sama (`universal9810`). Defconfig & DTS T575 stock harus diganti dari paket firmware resmi Samsung — lihat TODO di STATUS.md |

Pendekatan mainline **sengaja tidak dipakai**: repo
[`exynos-linux/samsung-gtactive3`](https://github.com/exynos-linux/samsung-gtactive3)
sudah menjalankan postmarketOS di T570 dengan kernel mainline, tetapi Ubuntu
Touch tidak dirancang berjalan di atas kernel mainline (butuh Halium + oFono +
hybris). Preseden Halium terdekat untuk SoC yang sama: port Droidian untuk
Galaxy Note10 Lite (`r7`, Exynos 9810).

## Spesifikasi target

- SoC: **Exynos 9810** (`universal9810`), CPU 4×Cortex-A55 + 4×Mongoose M3, GPU Mali-G72
- Layar: 8.0" 1920×1200 TFT
- RAM 4 GB, storage UFS 64 GB (+microSD), partisi terpisah SYSTEM/VENDOR/ODM/BOOT/RECOVERY (bukan dynamic-partition/super)
- Boot image: header **v2**, page size 2048, base `0x10000000`, `dt.img` Samsung terpisah, tail `SEANDROIDENFORCE` (parameter dari BoardConfig TWRP `gtactive3` — lihat PORTING.md)

## Cara build

```bash
./scripts/setup-host.sh   # dependensi host (Ubuntu/Pop!_OS 24.04)
./build.sh                # clone build-tools UBports, build kernel + image
                          # hasil: images/boot.img, images/system.img, images/rootfs.img
```

Di CI, workflow di `.github/workflows/build.yml` menjalankan hal yang sama dan
mengunggah `images/` sebagai artifact.

## Cara flashing

Samsung tidak punya fastboot — flashing lewat **Download Mode + Heimdall**.
Script [`scripts/flash.sh`](scripts/flash.sh) hanya mencetak perintah secara
default (dry-run); baca [docs/INSTALL.md](docs/INSTALL.md) sebelum menjalankan
apa pun, dan **backup firmware stock + EFS dulu**.

## Dokumentasi

- [docs/PORTING.md](docs/PORTING.md) — langkah porting dari nol sampai boot pertama
- [docs/STATUS.md](docs/STATUS.md) — checklist hardware & TODO terbuka
- [docs/INSTALL.md](docs/INSTALL.md) — flashing & cara kembali ke stock

## Referensi utama

- Panduan porting UBports: <https://docs.ubports.com/en/latest/porting/>
- Build tools resmi: <https://gitlab.com/ubports/community-ports/halium-generic-adaptation-build-tools>
- TWRP `gtactive3`: <https://github.com/ishi0/twrp_gtactive3>
- Kernel basis: <https://github.com/lessthanmuir/android_kernel_samsung_gtactive3cs>
