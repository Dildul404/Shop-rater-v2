# Skema Database shop_rater_v2

Engine InnoDB, charset utf8mb4, collation utf8mb4_0900_ai_ci. Semua `id` bertipe `bigint UNSIGNED AUTO_INCREMENT`.
Tanda **[baru]** = ditambahkan lewat migrasi 000011 ke atas. Selain itu berasal dari database awal (baseline, migrasi 000001–000010).

## Ringkasan relasi
- `users` 1—N `shops` (lewat `owner_id`, boleh NULL; dihapus → NULL)
- `categories` 1—N `shops`; `locations` 1—N `shops`; `locations` punya relasi ke dirinya sendiri (`parent_id`)
- `shops` 1—1 `shop_addresses`, `shop_contacts`, `shop_social_media`
- `shops` 1—N `shop_images`, `shop_operating_hours`, `shop_products`, `shop_reviews`, `shop_favorites`
- `users` 1—N `shop_reviews`, `shop_favorites`, `shop_review_reports` (sebagai pelapor)
- `shop_reviews` 1—0..1 `shop_review_replies`; `shop_reviews` 1—N `shop_review_reports`
- Hapus toko → semua tabel turunan `shop_*` ikut terhapus (CASCADE)

## users
| Kolom | Tipe | Keterangan |
|---|---|---|
| id | bigint PK | |
| name | varchar(150) | |
| email | varchar(255) | UNIQUE |
| password_hash | varchar(255) | hash bcrypt, jangan simpan password asli |
| role | enum('admin','owner','customer') | default `customer` |
| avatar_url | varchar(500) NULL | **[baru]** |
| status | enum('active','suspended') | **[baru]** default `active`; akun `suspended` tidak boleh login |
| created_at, updated_at | timestamp | |

## categories
id, name varchar(100), slug varchar(120) UNIQUE, icon varchar(255) NULL (nama ikon, mis. `coffee`), created_at, updated_at.

## locations
id, name varchar(150), type enum('province','city','district','village'), parent_id FK→locations (SET NULL), created_at.
Hierarki: provinsi → kota → kecamatan → desa.

## shops
| Kolom | Tipe | Keterangan |
|---|---|---|
| owner_id | FK→users NULL | pemilik toko |
| category_id | FK→categories | wajib |
| location_id | FK→locations | wajib |
| name, slug | varchar | slug UNIQUE |
| description | text | |
| latitude, longitude | decimal(10,7) | wajib |
| status | enum('pending','active','inactive','rejected') | default `pending`; Admin menyetujui/menolak |
| avg_rating | decimal(3,2) | **[baru]** rata-rata review `published`, default 0 |
| review_count | int UNSIGNED | **[baru]** jumlah review `published`, default 0 |
| created_at, updated_at | timestamp | |

Index: slug (unique), owner, category, location, (latitude, longitude), status.
Hanya toko berstatus `active` yang tampil ke User.

## shop_addresses (1:1)
shop_id PK/FK, street varchar(255), postal_code varchar(20) NULL, country varchar(100) default 'Indonesia'.

## shop_contacts (1:1)
shop_id PK/FK, phone varchar(30) wajib, email, whatsapp, website (semua NULL).

## shop_social_media (1:1)
shop_id PK/FK, instagram, facebook, tiktok (semua NULL).

## shop_images
id, shop_id FK, url varchar(500), alt varchar(255) NULL, is_primary tinyint(1) default 0, created_at.
Satu gambar utama per toko ditentukan lewat `is_primary = 1` (dijaga di kode Go).

## shop_operating_hours
id, shop_id FK, day_of_week tinyint (0–6), open_time, close_time (NULL jika tutup), is_closed tinyint(1), created_at.
UNIQUE (shop_id, day_of_week): satu baris per hari per toko.

## shop_reviews
| Kolom | Tipe | Keterangan |
|---|---|---|
| shop_id, user_id | FK | UNIQUE (shop_id, user_id): satu review per user per toko |
| rating | tinyint UNSIGNED | CHECK 1–5 |
| comment | text NULL | |
| status | enum('published','hidden') | **[baru]** default `published` |
| created_at, updated_at | timestamp | |

## shop_products **[tabel baru]**
id, shop_id FK (CASCADE), name varchar(150), description text NULL, price decimal(12,2) default 0, image_url varchar(500) NULL, is_active tinyint(1) default 1, created_at, updated_at.

## shop_review_replies **[tabel baru]**
id, review_id FK→shop_reviews (CASCADE, UNIQUE), owner_id FK→users (CASCADE), content text, created_at, updated_at.
Satu review maksimal satu balasan; yang membalas harus pemilik toko terkait.

## shop_favorites **[tabel baru]**
PK gabungan (user_id, shop_id), created_at. Keduanya FK dengan CASCADE.

## shop_review_reports **[tabel baru]**
| Kolom | Keterangan |
|---|---|
| review_id | FK→shop_reviews (CASCADE) |
| reporter_id | FK→users (CASCADE); pelapor |
| handled_by | FK→users NULL (SET NULL); Admin yang menangani |
| reason | varchar(150) |
| description | text NULL |
| status | enum('pending','resolved','rejected') default `pending` |
| handled_at | timestamp NULL |
| created_at | timestamp |
UNIQUE (review_id, reporter_id): satu pelapor hanya satu laporan per review.

## Aturan bisnis penting
1. `avg_rating` dan `review_count` dihitung ulang (dalam transaksi) setiap review dibuat, diubah, disembunyikan, atau dihapus. Hanya review `published` dihitung.
2. Review `hidden` tidak tampil ke User, tetapi tetap tersimpan untuk Admin.
3. Laporan `resolved` boleh diikuti Admin dengan menyetel review menjadi `hidden`.
4. Hapus pengguna (`users`) menghapus review, favorit, dan laporannya (CASCADE); toko miliknya tidak terhapus (`owner_id` jadi NULL).

## Data dummy awal (jangan diubah)
- users: 1 Administrator (admin), 2 Budi Santoso (owner), 3 Andi Pratama (customer)
- categories: 5 (Coffee Shop, Restaurant, Grocery Store, Bakery, Fashion)
- locations: 4 (Jawa Barat → Kota Bandung → Coblong → Dago)
- shops: 5, semua milik user 2 dan berstatus `active`
- shop_reviews: 5, semua dari user 3 (rating 4–5)
- shop_addresses, shop_contacts, shop_social_media, shop_images: masing-masing 5 baris; shop_operating_hours: 35 baris
