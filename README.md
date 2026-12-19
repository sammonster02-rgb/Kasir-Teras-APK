# Es Teh Teras Kasir

Starter aplikasi Flutter kasir offline-first untuk Android.

## Build APK melalui GitHub Actions
1. Upload seluruh isi folder ini ke repository GitHub branch `main`.
2. Buka tab Actions → Build Android APK → Run workflow.
3. Tunggu job selesai, lalu unduh artifact `Es-Teh-Teras-Kasir-APK`.
4. Ekstrak ZIP artifact dan pasang `app-release.apk` di perangkat Android.

## Login awal
- Owner: `123456`
- Kasir: `1111`

Segera ganti PIN awal sebelum operasional. Versi ini merupakan fondasi MVP: login PIN, katalog seed, keranjang, pembayaran dasar, shift, riwayat, dan laporan ringkas. Fitur printer Bluetooth, QRIS image, CRUD katalog, resep/stok otomatis, void Owner, backup/restore, serta laporan lanjutan belum diimplementasikan penuh dan wajib diuji sebelum dipakai untuk transaksi riil.

Package ID: `id.esteh.teras.kasir`
Min SDK: 24 (periksa konfigurasi hasil `flutter create`).
