# Panduan porting — Tab Active 3 (SM-T575) ke Ubuntu Touch

Mengikuti metode resmi UBports saat ini ("standalone kernel method"):
kernel stock Android dibangun terpisah, rootfs Ubuntu Touch prebuilt
diunduh oleh build-tools, lalu semuanya dipaketkan menjadi `boot.img` +
`system.img`/`rootfs.img`. **Tidak** ada build AOSP penuh.

Sumber acuan yang dipakai menyusun dokumen ini:

- Panduan UBports: <https://docs.ubports.com/en/latest/porting/build_and_boot/standalone_kernel_build.html>
- `deviceinfo.sample` + script di <https://gitlab.com/ubports/community-ports/halium-generic-adaptation-build-tools>
- BoardConfig TWRP `gtactive3`: <https://github.com/ishi0/twrp_gtactive3>
- Pengalaman port Halium SoC sama (Exynos 9810): <https://github.com/note10lite-droidian/docs>

## Langkah 0 — Persiapan device & backup (jangan dilewati)

1. Pastikan bootloader **unlocked** (`Download Mode` menampilkan
   `KG State: completed` / tidak ada kunci).
2. **Backup penuh firmware stock**: gunakan Odin/Heimdall untuk menyimpan
   partisi `EFS`, `BOOT`, `RECOVERY`, `SYSTEM`, `VENDOR`, `ODM`
   (atau minimal pastikan file firmware lengkap model+pda yang sama bisa
   diunduh ulang). Tanpa EFS, varian LTE tidak akan punya IMEI setelah
   salah flashing.
3. Catat versi firmware stock: **Settings → About → build number**, dan di PC:
   `getprop ro.build.version.release`, `getprop ro.product.device`
   (stdlib: `ro.vendor.build.version.release` untuk menentukan versi Halium).

## Langkah 1 — Verifikasi versi Halium & ekstrak parameter boot.img stock

Versi Halium di `deviceinfo` **harus** sama dengan versi Android pada
vendor stock:

| Android stock | `deviceinfo_halium_version` |
|---|---|
| 10 | `10` |
| 11 | `11` |
| 12 | `12` |

T575 terakhir menerima Android 12, tetapi device bisa saja masih di Android 10/11 —
**cek dulu**, lalu ubah `deviceinfo` bila perlu. File `bootimg_os_version` dan
`bootimg_os_patch_level` juga diambil dari header boot.img stock.

Ekstrak parameter & `dt.img` dari boot.img stock:

```bash
pip install mkbootimg   # menyediakan unpack_bootimg.py
./scripts/extract-stock-dtb.sh /path/ke/boot.img   # menghasilkan gtactive3.dtb
```

Hasil yang diharapkan di `deviceinfo` (sudah terisi dari BoardConfig TWRP
`gtactive3`, verifikasi tetap wajib):

- header version `2`, page size `2048`, base `0x10000000`
- kernel offset `0x00008000`, ramdisk offset `0x01000000`, tags offset `0x00000100`
- tail type `SEAndroid`, `dt.img` prebuilt Samsung

## Langkah 2 — Kernel source

Paket kernel resmi SM-T575 dari <https://opensource.samsung.com>
(cari `SM-T575`, unduh sesuai versi firmware) adalah sumber utama jangka panjang.

Status saat ini: `deviceinfo` menunjuk tree GitHub
`lessthanmuir/android_kernel_samsung_gtactive3cs` branch `lineage-19.1`
(platform `universal9810`, Android 12) agar pipeline CI bisa berjalan.
Catatan jujur:

- Tree tsb berasal dari varian **`gtactive3cs` = SM-T577U (AS)**, dan defconfig
  yang terdaftar di branch itu adalah `exynos9810-gtactive3ue_defconfig`.
- Device tree Lineage-nya menunjuk `exynos9810-gtactive3cs_defconfig` yang
  **tidak ada** di branch kernel tsb — inkonsistensi upstream yang harus
  diselesaikan saat mengganti ke source stock T575.
- Alternatif terbaik setelah device tersedia: ambil `/proc/config.gz` dari
  stock ROM, `make savedefconfig`, jadikan defconfig T575, lalu gabung
  `configs/halium.config` (metode #1 di panduan UBports).

Known issue turunan Samsung untuk ditinjau pada kernel 4.9 `universal9810`
(dari port Droidian `r7`; bukan janji berlaku 1:1 di tablet ini):

- `net/bluetooth/Makefile` + `hci_sock.c` — sebagian entri BT Samsung
  dikomentari vendor sehingga modul tidak ter-build walau config `=y`.
- Mali `kbase` gagal di PID namespace (`-ESRCH`) — berdampak ke Waydroid, bukan boot dasar.

## Langkah 3 — Build

```bash
./scripts/setup-host.sh
./build.sh        # clone build-tools -> build/, build kernel, unduh rootfs, paketkan images/
ls -lh images/    # boot.img, system.img, rootfs.img
```

Di GitHub Actions (workflow terjadwal manual / push ke `main`), artifact
`images/` terunggah dari job. Perhatian: runner standar GitHub terbatas
disknya — workflow sudah membersihkan area yang tidak perlu; bila sync
kernel+rootfs tetap melebihi kuota, pindahkan build ke runner yang lebih
besar atau self-hosted (lihat komentar di `.github/workflows/build.yml`).

Dependensi host minimal (panduan UBports): `bc bison build-essential
ca-certificates cpio curl flex git kmod libssl-dev libtinfo5 python2
unzip wget xz-utils img2simg jq`. Catatan: kernel 4.9 Samsung umumnya butuh
Python 2 untuk sebagian script build lama; di Ubuntu 24.04 siapkan bila error.

## Langkah 4 — Flash & boot pertama

Lihat [INSTALL.md](INSTALL.md). Iterasi debug standar:

- Boot tidak jalan sama sekali → cek ulang header/offsets/`dt.img`; coba
  `earlycon` + console yang benar di cmdline.
- Boot sampai logo Halium lalu berhenti → ambil log dari initramfs
  (breakpoint `break=`), periksa mount partisi (`ubuntu.img` di userdata
  vs `systempart`).
- UI tampil tapi touch/display salah orientasi → DeviceInfo/Mir overlay
  (langkah 5), belum tentu masalah kernel.

## Langkah 5 — Overlay & DeviceInfo (setelah boot)

Isi folder `overlay/` mengikuti halaman konfigurasi UBports
(DeviceInfo, Mir, Lomiri, Repowerd, PulseAudio/Android audio, WiFi):

- resolusi 1920×1200, densitas, `deviceinfo` hardware summary
- konfigurasi Mir untuk display internal + rotasi
- aturan udev sensor/touch, audio policy `android` (speaker/mic/headphone jack)

Detail per file disengaja **tidak** ditebak di scaffold ini; kerjakan setelah
boot pertama terverifikasi, per halaman konfigurasi di docs UBports.

## Langkah 6 — Modem LTE (terakhir, paling berat)

SM-T575 memakai modem Samsung Shannon. Setelah WiFi/display/audio stabil:

1. Verifikasi HAL radio termuat via hybris (`ro.radio` / `ril` props).
2. Tambahkan dukungan ofono untuk device ini di overlay.
3. Uji bertahap: deteksi SIM → sinyal → data → telepon.

Jangan jadikan modem syarat "boot pertama berhasil" — WiFi-only dulu.
