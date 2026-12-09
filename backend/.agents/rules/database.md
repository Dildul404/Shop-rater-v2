# Aturan Database (wajib diikuti)

## Keamanan data
- Database sudah berisi data dummy (3 users, 5 categories, 4 locations, 5 shops, 5 reviews, dll). Data ini TIDAK BOLEH diubah atau dihapus.
- Dilarang membuat migrasi atau query yang berisi `DROP TABLE`, `TRUNCATE`, `DELETE` massal, atau `UPDATE` pada data lama, kecuali pengguna memintanya secara eksplisit.
- Migrasi 000001–000010 adalah baseline. File-file itu tidak boleh diedit. Down-nya sengaja no-op.

## Cara mengubah struktur
- Buat migrasi baru dengan nomor berikutnya: `migrations/NNNNNN_nama_singkat.up.sql` dan `.down.sql`.
- Satu file = satu perubahan logis, satu statement jika memungkinkan.
- Kolom baru pada tabel yang sudah berisi data harus punya DEFAULT atau boleh NULL.
- Jika memakai `UPDATE` pada tabel dengan kolom `updated_at ... ON UPDATE CURRENT_TIMESTAMP`, sertakan `updated_at = updated_at`.
- Setelah migrasi baru dibuat, perbarui `docs/DATABASE_SCHEMA.md` dan `docs/ERD.md`.

## Konvensi
- Nama tabel: snake_case, plural; tabel turunan toko berawalan `shop_`.
- Primary key `id` bigint UNSIGNED AUTO_INCREMENT. Tabel 1:1 dengan shops memakai `shop_id` sebagai PK.
- Waktu: `created_at`, `updated_at` bertipe timestamp.
- Nilai peran di database: `admin`, `owner`, `customer` (`customer` = "User" di aplikasi).
- Status memakai ENUM; menambah nilai ENUM dilakukan lewat migrasi `ALTER TABLE ... MODIFY`.

## Kode Go
- Gunakan prepared statement / parameter binding, jangan menyusun SQL dengan string concat.
- Setiap review dibuat, diubah statusnya, atau dihapus: hitung ulang `shops.avg_rating` dan `shops.review_count` (hanya review berstatus `published`) dalam satu transaksi.
- Cek kepemilikan: Owner hanya boleh mengelola toko dengan `shops.owner_id` = id dirinya.
