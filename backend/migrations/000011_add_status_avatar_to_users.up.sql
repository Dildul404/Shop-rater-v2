-- Kolom baru. Baris lama otomatis berstatus 'active'. Data lama tidak diubah.
ALTER TABLE `users`
  ADD COLUMN `avatar_url` varchar(500) DEFAULT NULL AFTER `role`,
  ADD COLUMN `status` enum('active','suspended') NOT NULL DEFAULT 'active' AFTER `avatar_url`;
