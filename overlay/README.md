# overlay/

File konfigurasi spesifik device untuk rootfs Ubuntu Touch, diinstal oleh
build-tools UBports ke dalam image sebagai overlay system.

**Status: kosong (sengaja).** File overlay ditebak sekarang akan salah dan
menjadi sumber kebingungan saat debugging boot pertama. Isi folder ini
setelah boot dasar terverifikasi, mengikuti halaman konfigurasi resmi
UBports (menu "Configuring, testing and fixing"):

1. `DeviceInfo` — panel info hardware (nama, resolusi 1920×1200, baterai)
2. `Mir` — konfigurasi display internal, rotasi, gesture
3. `Lomiri` — faktor skala UI untuk layar 8" (±283 ppi)
4. `Repowerd` — tombol daya/volume, suspend
5. `Wifi` — blob/es.config BCM4375 dari vendor stock
6. `Sound` — policy PulseAudio modul Android (speaker/mic/headphone jack)
7. `hfd-service` — aturan force-stop/halting app per-device

Referensi yang dipakai saat mengisi folder ini nantinya harus dicatat di
commit message (boot log / file vendor stock yang menjadi sumber).
