# Instalasi & flashing (SM-T575, Samsung/Heimdall)

> ⚠️ Risiko bata (brick) ada pada setiap percobaan. **Jangan mulai sebelum
> backup firmware stock + partisi EFS selesai** (langkah 0 di PORTING.md).
> Paperwork ini sengaja lebih panjang dari perintah flashing-nya.

## Prasyarat PC

- Linux dengan `heimdall` terpasang (`heimdall version` jalan)
- File dari build: `images/boot.img`, `images/system.img`, `images/rootfs.img`
- Versi firmware stock yang sama persis dengan device (untuk jalur kembali)
- Kabel USB data yang baik; baterai ≥ 50%

## Masuk Download Mode

Tablet mati → tahan `Volume Bawah + Volume Atas` sambil colok USB
(varian Active: kombinasi tombol daya + volume bawah + volume atas),
atau dari Android: `adb reboot download`.

## Flash

Heimdall pada Samsung: **satu perintah flash per sesi Download Mode**.
Setelah tiap perintah, cabut paksa reboot dengan `Volume Bawah + Daya`
lalu masuk Download Mode lagi untuk perintah berikutnya.

Urutan untuk port ini (rootfs di-push ke userdata, bukan system-as-root):

```bash
# 1) boot.img ke partisi BOOT
heimdall flash --BOOT images/boot.img --no-reboot
#    reboot ke Download Mode lagi:
heimdall flash --DATA images/rootfs.img --no-reboot   # BILA rootfs.img memang untuk DATA
```

> Nama partisi mengikuti `.pit`/TWRP fstab device: `BOOT`, `SYSTEM`,
> `VENDOR`, `ODM`, `USERDATA` (`DATA` di Heimdall). **Selalu cek dengan
> `heimdall print-pit`** di device kamu dan sesuaikan nama flag-nya —
> jangan menyalin nama dari dokumen ini secara membabi buta.

Script [`scripts/flash.sh`](../scripts/flash.sh) hanya **mencetak** urutan
perintah (dry-run) secara default. Tambahkan `--execute` hanya bila kamu
sudah yakin dan backup sudah ada di tangan.

## Kembali ke stock (undo)

1. Download firmware resmi SM-T575 yang sama (model + PDA/CSC persis).
2. Flash semua partisi stock dengan Odin (Windows) atau Heimdall per
   partisi dari file pit/firmware tersebut.
3. Jangan pernah flash partisi `EFS` dari firmware device lain.

## Troubleshooting cepat

| Gejala | Kemungkinan penyebab | Cek |
|---|---|---|
| Heimdall `ERROR: Failed to receive handshake` | Driver/udev, kabel, sesi sudah dipakai | Cabut-colok, `heimdall detect`, reboot Download Mode |
| Boot loop ke logo Samsung | Header/`dt.img` salah, atau `SEANDROIDENFORCE` hilang | Bandingkan dengan boot.img stock via `unpack_bootimg.py` |
| Logo Halium, berhenti | Mount rootfs gagal (userdata terenkripsi footer) | Log initramfs; pertimbangkan `systempart` + flash ke SYSTEM |
| Layar hitam, LED indikator saja | Console/cmdline bukan root cause; masalah DPU/GPU HAL | Test boot.img stock dengan kernel ini saja (isolasi variabel) |
