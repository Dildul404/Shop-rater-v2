-- Status review. Review lama otomatis 'published'. Data lama tidak diubah.
ALTER TABLE `shop_reviews`
  ADD COLUMN `status` enum('published','hidden') NOT NULL DEFAULT 'published' AFTER `comment`,
  ADD KEY `idx_shop_reviews_status` (`status`);
