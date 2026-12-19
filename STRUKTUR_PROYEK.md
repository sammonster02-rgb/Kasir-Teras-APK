# Arsitektur & Struktur Proyek

## Identitas Aplikasi
- Nama tampilan: **Es Teh Teras Kasir**
- Package ID: `id.esteh.teras.kasir` (ganti sesuai domain Anda)
- Min SDK 24, target SDK terbaru yang didukung Flutter stable

## Struktur Folder (feature-first)

```
lib/
├─ main.dart
├─ app.dart                      # MaterialApp.router, tema, locale id_ID
├─ core/
│  ├─ theme/                     # app_colors.dart, app_theme.dart
│  ├─ router/                    # app_router.dart (go_router + guard login/shift)
│  ├─ database/                  # app_database.dart (Drift), tables, migrations, seed
│  ├─ utils/                     # rupiah_formatter.dart, date_utils.dart, pin_hasher.dart
│  └─ widgets/                   # tombol, kartu, state kosong/error/loading yang dipakai ulang
├─ features/
│  ├─ auth/                      # login PIN, ganti PIN
│  ├─ shift/                     # buka/tutup shift
│  ├─ pos/                       # layar kasir, keranjang, opsi produk, hold order
│  ├─ payment/                   # pembayaran, kembalian, konfirmasi
│  ├─ receipt/                   # builder struk, printer bluetooth, PDF/gambar
│  ├─ history/                   # riwayat, detail, void
│  ├─ catalog/                   # CRUD kategori, produk, varian, topping
│  ├─ inventory/                 # bahan, resep, pergerakan stok
│  ├─ reports/                   # dashboard, laporan, ekspor CSV
│  └─ settings/                  # profil toko, printer, backup/restore, tema
└─ l10n/                         # string Bahasa Indonesia
test/
├─ pricing_calculator_test.dart
├─ receipt_number_test.dart
└─ transaction_repository_test.dart
assets/
├─ fonts/                        # PlusJakartaSans, Inter
├─ images/                       # logo, ilustrasi kosong
└─ seed/menu_es_teh_teras.json
```

Setiap fitur memiliki subfolder `data/` (repositori, DAO), `domain/` (model, use case), `presentation/` (halaman, widget, controller Riverpod).

## Alur Data Transaksi
`PosController (keranjang)` → `PricingCalculator` (murni, mudah dites) → `PaymentController` → `TransactionRepository.createTransaction()` (satu `db.transaction`: tulis transaksi + item + topping, kurangi stok, buat nomor struk) → `ReceiptService` (cetak/bagikan).

## Keamanan
- PIN: hash SHA-256 + salt acak per pengguna (atau paket argon2/bcrypt yang terawat).
- Backup: salin file SQLite ke folder pilihan pengguna melalui system file picker.
- Tanpa izin internet pada manifest kecuali memang dibutuhkan.

## Pengujian
- Unit test untuk `PricingCalculator`, penomoran struk, repositori transaksi (database in-memory).
- Widget test untuk alur kasir: pilih menu → opsi → keranjang → bayar.
