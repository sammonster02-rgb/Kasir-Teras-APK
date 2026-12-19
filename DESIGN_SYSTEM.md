# Design System — Es Teh Teras

Kesan yang dituju: **segar, bersih, tepercaya, cepat dipakai**. Terinspirasi daun teh dan teh amber di gelas bening.

## 1. Warna
| Token | Hex | Pemakaian |
|---|---|---|
| `primary` | `#0F5B45` | Tombol utama, AppBar aktif, ikon utama |
| `primaryContainer` | `#D6EFE4` | Chip terpilih, latar highlight |
| `onPrimary` | `#FFFFFF` | Teks di atas primary |
| `secondary` (amber teh) | `#D98A1F` | Aksen, harga, badge, CTA kedua |
| `secondaryContainer` | `#FCEBCB` | Latar badge/peringatan lembut |
| `background` | `#FAF7F2` | Latar layar (krem hangat) |
| `surface` | `#FFFFFF` | Kartu, sheet |
| `surfaceVariant` | `#F1ECE3` | Input, area netral |
| `outline` | `#D9D2C5` | Garis tipis, pembatas |
| `onSurface` | `#1C2420` | Teks utama |
| `onSurfaceVariant` | `#5B665F` | Teks sekunder |
| `success` | `#2E8B57` | Transaksi berhasil, stok aman |
| `warning` | `#E5A100` | Stok menipis |
| `error` | `#C0392B` | Void, hapus, galat |

Mode gelap: latar `#101613`, surface `#18201C`, primary `#5FCB9F`, secondary `#F0B050`. Pertahankan kontras ≥ 4.5:1.

## 2. Tipografi
- Judul & angka penting: **Plus Jakarta Sans** (SemiBold/Bold)
- Isi & label: **Inter** (Regular/Medium)
- Angka harga memakai `tabularFigures` agar rapi sejajar.

| Gaya | Ukuran/Berat | Pemakaian |
|---|---|---|
| Display | 32 / 700 | Total pembayaran |
| Headline | 22 / 600 | Judul layar |
| Title | 16 / 600 | Nama produk, judul kartu |
| Body | 14 / 400 | Teks umum |
| Label | 12 / 500 | Chip, caption |

Bundel file font di `assets/fonts/` (jangan mengunduh saat runtime, karena aplikasi harus offline).

## 3. Bentuk, Jarak, Elevasi
- Skala jarak: 4 · 8 · 12 · 16 · 24 · 32
- Radius: kartu 16, tombol 14, chip 999 (pil), bottom sheet 24 (sudut atas)
- Elevasi rendah; andalkan garis `outline` 1px dan bayangan sangat halus (blur 12, opasitas 6%)
- Target sentuh minimum 48×48 dp

## 4. Komponen Kunci
1. **Kartu Menu** — gambar/ikon gelas 1:1 di atas, nama (maks 2 baris), harga amber tebal; badge "Habis" bila nonaktif; ketuk memberi umpan balik skala 0.97.
2. **Chip Kategori** — pil; terpilih = isi `primary`, teks putih.
3. **Bottom Sheet Opsi** — handle, nama + harga dinamis di atas, grup opsi (radio/checkbox berbentuk chip), stepper jumlah, tombol "Tambah • Rp xx.xxx" lebar penuh di bawah.
4. **Bar Keranjang** (portrait) — sticky di bawah: jumlah item + total + tombol "Bayar"; ketuk membuka keranjang penuh.
5. **Panel Keranjang** (tablet) — kolom kanan lebar 360–400 dp.
6. **Keypad Pembayaran** — grid angka besar, tombol uang cepat di atasnya, kembalian ditampilkan hijau besar.
7. **Kartu Statistik** — angka besar, label kecil, indikator naik/turun.
8. **Struk (preview)** — gaya kertas dengan font monospace.

## 5. Layout per Layar
- **Login PIN**: logo gelas + nama, titik indikator PIN, keypad 3×4.
- **Kasir (HP)**: AppBar (nama toko, shift, menu) → pencarian → chip kategori → grid 2 kolom → bar keranjang sticky.
- **Kasir (tablet/landscape)**: grid 3–4 kolom kiri, panel keranjang kanan.
- **Pembayaran**: ringkasan atas, pilih metode (segmented), keypad/QR, tombol "Selesaikan".
- **Riwayat**: grup per tanggal, baris dengan no. struk, jam, total, status.
- **Laporan**: kartu statistik → grafik batang per jam/hari → daftar terlaris.

## 6. Ikonografi & Ilustrasi
- Ikon: Material Symbols Rounded (gaya konsisten, stroke 2).
- Ikon aplikasi: gelas bening berisi teh amber dengan es dan sehelai daun hijau, latar hijau `#0F5B45`. Buat sebagai SVG sederhana lalu ekspor ke adaptive icon (foreground + background).
- Ilustrasi kosong: garis sederhana satu warna `primary` 40% opasitas.

## 7. Gerak
- Durasi 150–250 ms, kurva `easeOutCubic`.
- Item masuk keranjang: animasi kecil ikon terbang atau bounce pada bar keranjang.
- Hindari animasi panjang; kasir butuh kecepatan.

## 8. Nada Bahasa (microcopy)
Singkat, ramah, jelas. Contoh: "Keranjang masih kosong", "Uang kurang Rp 5.000", "Transaksi berhasil 🎉" (emoji hanya di konfirmasi), "Yakin void transaksi ini?".
