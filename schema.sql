-- Skema referensi (SQLite). Terjemahkan ke tabel Drift.
-- Semua uang = INTEGER rupiah. Waktu = INTEGER epoch milidetik (UTC), tampilkan di WIB.

PRAGMA foreign_keys = ON;

CREATE TABLE users (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  name          TEXT    NOT NULL,
  role          TEXT    NOT NULL CHECK (role IN ('owner','kasir')),
  pin_hash      TEXT    NOT NULL,
  pin_salt      TEXT    NOT NULL,
  is_active     INTEGER NOT NULL DEFAULT 1,
  created_at    INTEGER NOT NULL
);

CREATE TABLE categories (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  name        TEXT    NOT NULL UNIQUE,
  sort_order  INTEGER NOT NULL DEFAULT 0,
  is_active   INTEGER NOT NULL DEFAULT 1
);

CREATE TABLE products (
  id           INTEGER PRIMARY KEY AUTOINCREMENT,
  category_id  INTEGER NOT NULL REFERENCES categories(id),
  name         TEXT    NOT NULL,
  description  TEXT,
  image_path   TEXT,
  is_active    INTEGER NOT NULL DEFAULT 1,   -- 0 = habis/nonaktif
  sort_order   INTEGER NOT NULL DEFAULT 0,
  created_at   INTEGER NOT NULL
);

-- Varian ukuran: tiap produk minimal 1 varian
CREATE TABLE product_variants (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  product_id  INTEGER NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  name        TEXT    NOT NULL,              -- Regular / Large
  price       INTEGER NOT NULL CHECK (price > 0),
  sort_order  INTEGER NOT NULL DEFAULT 0,
  is_active   INTEGER NOT NULL DEFAULT 1
);

CREATE TABLE toppings (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  name        TEXT    NOT NULL UNIQUE,
  price       INTEGER NOT NULL CHECK (price >= 0),
  is_active   INTEGER NOT NULL DEFAULT 1
);

-- Bahan & resep (opsional)
CREATE TABLE ingredients (
  id           INTEGER PRIMARY KEY AUTOINCREMENT,
  name         TEXT    NOT NULL UNIQUE,
  unit         TEXT    NOT NULL,             -- gram, ml, pcs
  stock        REAL    NOT NULL DEFAULT 0,
  min_stock    REAL    NOT NULL DEFAULT 0
);

CREATE TABLE recipes (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  variant_id    INTEGER NOT NULL REFERENCES product_variants(id) ON DELETE CASCADE,
  ingredient_id INTEGER NOT NULL REFERENCES ingredients(id),
  qty           REAL    NOT NULL CHECK (qty > 0)
);

CREATE TABLE stock_movements (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  ingredient_id INTEGER NOT NULL REFERENCES ingredients(id),
  type          TEXT    NOT NULL CHECK (type IN ('masuk','keluar','penyesuaian','penjualan','void')),
  qty           REAL    NOT NULL,
  note          TEXT,
  ref_transaction_id INTEGER REFERENCES transactions(id),
  created_at    INTEGER NOT NULL
);

CREATE TABLE shifts (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id         INTEGER NOT NULL REFERENCES users(id),
  opened_at       INTEGER NOT NULL,
  closed_at       INTEGER,
  opening_cash    INTEGER NOT NULL DEFAULT 0,
  closing_cash    INTEGER,                   -- uang fisik saat tutup
  expected_cash   INTEGER,                   -- dihitung sistem
  note            TEXT
);

CREATE TABLE transactions (
  id               INTEGER PRIMARY KEY AUTOINCREMENT,
  receipt_no       TEXT    NOT NULL UNIQUE,  -- ETT-YYYYMMDD-0001
  shift_id         INTEGER NOT NULL REFERENCES shifts(id),
  user_id          INTEGER NOT NULL REFERENCES users(id),
  created_at       INTEGER NOT NULL,
  subtotal         INTEGER NOT NULL,
  discount_type    TEXT    CHECK (discount_type IN ('nominal','persen')),
  discount_value   INTEGER NOT NULL DEFAULT 0,
  discount_amount  INTEGER NOT NULL DEFAULT 0,
  tax_amount       INTEGER NOT NULL DEFAULT 0,
  rounding         INTEGER NOT NULL DEFAULT 0,
  total            INTEGER NOT NULL,
  payment_method   TEXT    NOT NULL CHECK (payment_method IN ('tunai','qris','transfer')),
  cash_received    INTEGER,
  change_amount    INTEGER,
  status           TEXT    NOT NULL DEFAULT 'selesai' CHECK (status IN ('selesai','void')),
  void_reason      TEXT,
  voided_by        INTEGER REFERENCES users(id),
  voided_at        INTEGER,
  note             TEXT
);

CREATE TABLE transaction_items (
  id               INTEGER PRIMARY KEY AUTOINCREMENT,
  transaction_id   INTEGER NOT NULL REFERENCES transactions(id) ON DELETE CASCADE,
  product_id       INTEGER REFERENCES products(id),
  variant_id       INTEGER REFERENCES product_variants(id),
  product_name     TEXT    NOT NULL,         -- snapshot
  variant_name     TEXT    NOT NULL,         -- snapshot
  unit_price       INTEGER NOT NULL,         -- snapshot harga varian
  qty              INTEGER NOT NULL CHECK (qty > 0),
  sugar_level      TEXT,                     -- normal / less / tanpa
  ice_level        TEXT,                     -- normal / less / tanpa
  note             TEXT,
  line_total       INTEGER NOT NULL          -- (unit_price + topping) * qty
);

CREATE TABLE transaction_item_toppings (
  id               INTEGER PRIMARY KEY AUTOINCREMENT,
  item_id          INTEGER NOT NULL REFERENCES transaction_items(id) ON DELETE CASCADE,
  topping_id       INTEGER REFERENCES toppings(id),
  topping_name     TEXT    NOT NULL,         -- snapshot
  price            INTEGER NOT NULL          -- snapshot
);

-- Pesanan yang ditahan (hold)
CREATE TABLE held_orders (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  label       TEXT,
  payload     TEXT    NOT NULL,              -- JSON keranjang
  created_at  INTEGER NOT NULL
);

CREATE TABLE app_settings (
  key    TEXT PRIMARY KEY,
  value  TEXT
);
-- key yang dipakai: store_name, store_address, store_phone, receipt_footer,
-- tax_percent, rounding_to, printer_mac, qris_image_path, theme_mode

CREATE INDEX idx_tx_created   ON transactions(created_at);
CREATE INDEX idx_tx_status    ON transactions(status);
CREATE INDEX idx_items_tx     ON transaction_items(transaction_id);
CREATE INDEX idx_products_cat ON products(category_id);
