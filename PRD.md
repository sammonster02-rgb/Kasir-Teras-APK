# PRD — Kasir Es Teh Teras

Versi 1.0 · Platform: Android (APK) · Mode: offline-first

## 1. Tujuan
Mempercepat pencatatan penjualan di kedai, mengurangi salah hitung, dan memberi pemilik laporan harian yang akurat tanpa perlu internet.

## 2. Peran Pengguna
| Peran | Hak akses |
|---|---|
| **Kasir** | Buka/tutup shift, transaksi, cetak ulang struk, lihat riwayat shift sendiri |
| **Owner** | Semua akses kasir + kelola menu, stok, laporan, void transaksi, pengaturan, backup |

Login memakai **PIN 4–6 digit**. PIN awal (seed): Owner `123456`, Kasir `1111`. Wajib diganti saat pertama kali login Owner.

## 3. Fitur & Alur

### 3.1 Shift Kas
- Kasir wajib **membuka shift** (input modal awal kas) sebelum transaksi.
- **Tutup shift**: sistem menampilkan ringkasan (total tunai, QRIS, transfer, jumlah transaksi); kasir mengisi uang fisik di laci → sistem menghitung selisih.

### 3.2 Layar Kasir (inti)
- Kategori sebagai chip horizontal: Semua, Es Teh, Teh Susu, Teh Buah, Teh Panas, Topping, Makanan Ringan.
- Pencarian menu; tampilan grid kartu (foto/ikon, nama, harga mulai dari).
- Ketuk menu → **bottom sheet opsi**:
  - Ukuran (mis. Regular / Large) — harga mengikuti varian
  - Level gula: Normal, Less, Tanpa
  - Level es: Normal, Less, Tanpa
  - Topping (multi-pilih, tiap topping punya harga)
  - Catatan bebas, jumlah (stepper)
- **Keranjang**: ubah jumlah, edit opsi, hapus item, hapus semua (dengan konfirmasi).
- Subtotal, diskon (nominal atau persen), pajak opsional (diatur di pengaturan, default 0%), total.
- Fitur **Simpan pesanan (hold)** untuk antrean sementara, bisa dipanggil lagi.

### 3.3 Pembayaran
- Metode: **Tunai**, **QRIS** (konfirmasi manual oleh kasir, tampilkan gambar QR toko dari pengaturan), **Transfer**.
- Tunai: tombol uang cepat (Uang Pas, 10.000, 20.000, 50.000, 100.000), hitung **kembalian** otomatis; tidak bisa selesai bila uang kurang.
- Setelah sukses: layar konfirmasi → tombol **Cetak Struk**, **Bagikan**, **Transaksi Baru**.

### 3.4 Struk
- Format thermal 58mm: logo teks "ES TEH TERAS", alamat, no. struk, tanggal-jam, kasir, daftar item (+opsi & topping), subtotal, diskon, total, metode, tunai, kembalian, footer ("Terima kasih, sampai jumpa lagi!").
- Pilih printer Bluetooth di Pengaturan; tes cetak.
- Bagikan struk sebagai PDF/gambar (WhatsApp dll.).

### 3.5 Riwayat Transaksi
- Daftar per hari, filter tanggal, metode, kasir; cari no. struk.
- Detail transaksi + **cetak ulang**.
- **Void**: wajib PIN Owner + alasan; transaksi ditandai `VOID`, tidak dihapus, stok dikembalikan, dikeluarkan dari laporan penjualan.

### 3.6 Kelola Menu (Owner)
- CRUD kategori, produk, varian ukuran, topping, aktif/nonaktif (menu habis).
- Foto produk opsional (kamera/galeri, dikompres ≤ 300 KB).
- Urutan tampilan bisa diatur.

### 3.7 Stok Bahan Sederhana (Owner)
- Daftar bahan (teh, gula, susu, gelas, sedotan, dsb.) dengan satuan & batas minimum.
- Resep per produk/varian (opsional) → stok berkurang otomatis saat transaksi.
- Peringatan stok menipis di dashboard.

### 3.8 Laporan (Owner)
- Dashboard: omzet hari ini, jumlah transaksi, rata-rata per transaksi, produk terlaris, grafik per jam.
- Laporan harian / mingguan / bulanan / rentang bebas: omzet, diskon, per metode bayar, per kategori, per kasir.
- Ekspor **CSV** dan bagikan ringkasan sebagai PDF.

### 3.9 Pengaturan
- Profil toko (nama, alamat, telepon, footer struk, gambar QRIS), pajak, pembulatan (opsional: ke Rp 100), printer, ganti PIN, **backup/restore** database (file lokal), tema terang/gelap.

## 4. Aturan Bisnis
1. Uang = integer rupiah; pembulatan dilakukan sekali di total akhir.
2. Diskon persen dihitung dari subtotal, dibatasi 0–100%; diskon nominal tidak boleh melebihi subtotal.
3. Harga item = harga varian + Σ harga topping, dikali jumlah. Harga disalin (snapshot) ke tabel item transaksi sehingga perubahan harga tidak mengubah riwayat.
4. Nomor struk: `ETT-YYYYMMDD-NNNN`, urutan reset tiap hari.
5. Transaksi tidak boleh diedit setelah selesai; hanya bisa di-void.
6. Menu nonaktif tidak tampil di layar kasir tetapi tetap ada di riwayat.

## 5. Kebutuhan Non-Fungsional
- Cold start < 3 detik di HP kelas menengah; menambah item ke keranjang terasa instan (< 100 ms).
- Berjalan penuh tanpa internet.
- Min SDK Android 7.0 (API 24).
- Ukuran APK ≤ 40 MB.
- Data aman: PIN disimpan sebagai hash + salt, bukan teks biasa.
- Aksesibilitas: kontras teks ≥ 4.5:1, skala font sistem didukung.

## 6. Kriteria Penerimaan (ringkas)
- [ ] Kasir dapat menyelesaikan transaksi 3 item + topping + bayar tunai dalam ≤ 30 detik.
- [ ] Total, diskon, kembalian selalu benar (lolos unit test).
- [ ] Struk tercetak rapi di printer 58mm dan dapat dibagikan sebagai PDF.
- [ ] Void hanya bisa dengan PIN Owner dan memengaruhi laporan dengan benar.
- [ ] Laporan harian cocok dengan jumlah semua transaksi tidak-void.
- [ ] Backup lalu restore mengembalikan data identik.
- [ ] `flutter analyze` bersih; APK release dapat di-install dan berjalan di perangkat nyata.

## 7. Di Luar Cakupan (v1)
Sinkronisasi cloud, multi-outlet, integrasi payment gateway/QRIS dinamis, aplikasi pelanggan, program loyalti, pesanan online.
