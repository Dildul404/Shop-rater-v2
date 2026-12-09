-- Kolom ringkasan rating (denormalisasi) agar beranda/jelajahi toko cepat.
ALTER TABLE `shops`
  ADD COLUMN `avg_rating` decimal(3,2) NOT NULL DEFAULT 0.00 AFTER `status`,
  ADD COLUMN `review_count` int UNSIGNED NOT NULL DEFAULT 0 AFTER `avg_rating`;
