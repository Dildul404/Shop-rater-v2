# Gambaran Proyek

Website untuk menilai (rating) dan mengulas (review) toko. Dibuat sebagai proyek akhir PKL, jadi desain dijaga sederhana namun mudah dikembangkan.

## Stack
- Frontend: Nuxt
- Backend: Go
- Database: MySQL 8.4 (collation utf8mb4_0900_ai_ci)
- Migrasi: golang-migrate (file `.up.sql` / `.down.sql`)

## Peran
Kolom `users.role`: `admin`, `owner`, `customer`. Di antarmuka, `customer` disebut "User".

### Owner
1. Dashboard overview
2. Manajemen profil toko → `shops`, `shop_addresses`, `shop_contacts`, `shop_social_media`, `shop_images`, `shop_operating_hours`
3. Manajemen produk → `shop_products`
4. Manajemen review → `shop_reviews`
5. Balas review → `shop_review_replies`
6. Laporan review → `shop_review_reports`
7. Laporan & statistik → query agregat

### Admin
1. Dashboard overview
2. Manajemen toko (setujui/tolak lewat `shops.status`)
3. Manajemen pengguna → `users` (termasuk `status`)
4. Manajemen review → `shop_reviews` (sembunyikan lewat `status = hidden`)
5. Manajemen kategori → `categories`
6. Manajemen laporan → `shop_review_reports`
7. Laporan & statistik → query agregat

### User
1. Login & register → `users`
2. Beranda → `shops` (memakai `avg_rating`, `review_count`)
3. Jelajahi toko → `shops`, `categories`, `locations`
4. Detail toko → `shops` + tabel `shop_*` turunannya
5. Rating & review → `shop_reviews`
6. Toko favorit → `shop_favorites`
7. Profil & riwayat review → `users`, `shop_reviews`

Dashboard dan laporan & statistik tidak punya tabel khusus; datanya dihitung dari tabel yang ada.
