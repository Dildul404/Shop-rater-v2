# Panduan Migrasi

Migrasi memakai [golang-migrate](https://github.com/golang-migrate/migrate). Setiap perubahan = sepasang file di `migrations/`:
`NNNNNN_nama.up.sql` (menerapkan) dan `NNNNNN_nama.down.sql` (membatalkan). Versi yang sudah diterapkan dicatat di tabel `schema_migrations`.

## Daftar migrasi

| No | Nama | Jenis | Dampak ke data lama |
|---|---|---|---|
| 000001–000010 | create users, categories, locations, shops, shop_addresses, shop_contacts, shop_social_media, shop_images, shop_operating_hours, shop_reviews | Baseline (`CREATE TABLE IF NOT EXISTS`) | Tidak ada. Tabel yang sudah ada dilewati. |
| 000011 | add_status_avatar_to_users | Tambah kolom | Tidak ada. Baris lama berstatus `active`. |
| 000012 | add_rating_summary_to_shops | Tambah kolom | Tidak ada. Default 0. |
| 000013 | add_status_to_shop_reviews | Tambah kolom + index | Tidak ada. Review lama `published`. |
| 000014 | add_rating_check_to_shop_reviews | CHECK rating 1–5 | Tidak ada. Data lama sudah valid. |
| 000015 | backfill_shops_rating_summary | Isi kolom baru | Hanya menulis `avg_rating` dan `review_count`. Kolom lama, termasuk `updated_at`, tetap. |
| 000016 | create_shop_products | Tabel baru | Tidak ada |
| 000017 | create_shop_review_replies | Tabel baru | Tidak ada |
| 000018 | create_shop_favorites | Tabel baru | Tidak ada |
| 000019 | create_shop_review_reports | Tabel baru | Tidak ada |

Jaminan keamanan data dummy:
- Tidak ada `DROP`, `TRUNCATE`, `DELETE`, atau `INSERT` pada tabel lama di arah `up`.
- Down untuk 000001–000010 adalah no-op (`SELECT 1;`), jadi `migrate down` tidak akan menghapus tabel awal beserta datanya.
- Down untuk 000011–000019 hanya menghapus kolom atau tabel baru.

## 1. Persiapan (sekali saja)

Instal CLI `migrate` dengan driver MySQL:

```bash
go install -tags 'mysql' github.com/golang-migrate/migrate/v4/cmd/migrate@latest
```

Alternatif: `brew install golang-migrate` (macOS) atau `scoop install migrate` (Windows). Pastikan `migrate -version` berjalan.

Salin `.env.example` menjadi `.env`, lalu isi `DB_USER`, `DB_PASS`, dan lainnya. Jika password mengandung karakter khusus (`@`, `:`, `/`), tulis dalam bentuk URL-encoded.

## 2. Skenario A — database yang sudah ada (berisi data dummy)

Ini kondisi Anda sekarang.

```bash
# 1. Backup dulu (wajib)
make backup

# 2. Terapkan semua migrasi
make migrate-up

# 3. Cek versi, harus 19
make migrate-version
```

Tanpa `make`:

```bash
migrate -path migrations \
  -database "mysql://root:PASSWORD@tcp(127.0.0.1:3306)/shop_rater_v2?multiStatements=true" up
```

Migrasi 1–10 hanya "dilewati" karena tabelnya sudah ada (MySQL hanya memberi warning). Perubahan nyata baru terjadi mulai migrasi 11.

## 3. Skenario B — database baru / mesin lain

```bash
# buat database kosong
mysql -u root -p -e "CREATE DATABASE shop_rater_v2 CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;"

# impor data dummy asli (file ini tidak boleh diedit)
mysql -u root -p shop_rater_v2 < database/shop_rater_v2_original.sql

# terapkan migrasi
make migrate-up
```

Jika hanya ingin struktur tanpa data dummy, lewati langkah impor; `make migrate-up` akan membuat semua tabel.

## 4. Verifikasi

Jalankan di MySQL setelah migrasi. Jumlah baris harus sama dengan data awal:

```sql
SELECT 'users' t, COUNT(*) n FROM users            -- 3
UNION ALL SELECT 'categories', COUNT(*) FROM categories      -- 5
UNION ALL SELECT 'locations', COUNT(*) FROM locations        -- 4
UNION ALL SELECT 'shops', COUNT(*) FROM shops                -- 5
UNION ALL SELECT 'shop_reviews', COUNT(*) FROM shop_reviews  -- 5
UNION ALL SELECT 'shop_operating_hours', COUNT(*) FROM shop_operating_hours; -- 35

SELECT id, name, avg_rating, review_count, updated_at FROM shops;
```

`updated_at` toko harus tetap `2026-11-13 02:08:09`.

## 5. Perintah harian

| Tujuan | Perintah |
|---|---|
| Terapkan semua migrasi baru | `make migrate-up` |
| Batalkan 1 migrasi terakhir | `make migrate-down-1` |
| Lihat versi saat ini | `make migrate-version` |
| Buat file migrasi baru | `make migrate-new name=add_phone_to_users` |
| Backup database | `make backup` |

Penting:
- Jangan menjalankan `migrate down` tanpa angka. Selalu `down 1`.
- Jangan mengedit file migrasi yang sudah pernah dijalankan. Buat migrasi baru.
- Jika migrasi gagal di tengah dan status menjadi "dirty", perbaiki masalahnya secara manual, lalu `make migrate-force v=<versi terakhir yang berhasil>` dan jalankan `make migrate-up` lagi. MySQL tidak membatalkan DDL otomatis (tidak ada rollback), jadi cek kondisi tabel dulu.

## 6. Membuat migrasi baru

```bash
make migrate-new name=add_phone_to_users
# hasil: migrations/000020_add_phone_to_users.up.sql dan .down.sql
```

Aturan:
1. Tulis satu perubahan per file.
2. Kolom baru pada tabel berisi data harus punya `DEFAULT` atau boleh `NULL`.
3. Tulis `down` yang membatalkan `up`, tetapi jangan pernah men-drop tabel lama yang berisi data dummy.
4. Perbarui `docs/DATABASE_SCHEMA.md` dan `docs/ERD.md`.

## 7. Menjalankan migrasi dari kode Go (opsional)

```go
import (
    "github.com/golang-migrate/migrate/v4"
    _ "github.com/golang-migrate/migrate/v4/database/mysql"
    _ "github.com/golang-migrate/migrate/v4/source/file"
)

m, err := migrate.New(
    "file://migrations",
    "mysql://user:pass@tcp(127.0.0.1:3306)/shop_rater_v2?multiStatements=true",
)
if err != nil { log.Fatal(err) }
if err := m.Up(); err != nil && err != migrate.ErrNoChange { log.Fatal(err) }
```

Untuk proyek PKL, menjalankan lewat CLI (`make migrate-up`) lebih sederhana dan lebih aman.
