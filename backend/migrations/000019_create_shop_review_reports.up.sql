-- Tabel baru: laporan review (Owner/User melapor, Admin menangani).
CREATE TABLE IF NOT EXISTS `shop_review_reports` (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `review_id` bigint UNSIGNED NOT NULL,
  `reporter_id` bigint UNSIGNED NOT NULL,
  `handled_by` bigint UNSIGNED DEFAULT NULL,
  `reason` varchar(150) NOT NULL,
  `description` text,
  `status` enum('pending','resolved','rejected') NOT NULL DEFAULT 'pending',
  `handled_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_review_reporter` (`review_id`,`reporter_id`),
  KEY `idx_review_reports_reporter` (`reporter_id`),
  KEY `idx_review_reports_handler` (`handled_by`),
  KEY `idx_review_reports_status` (`status`),
  CONSTRAINT `fk_review_reports_review` FOREIGN KEY (`review_id`) REFERENCES `shop_reviews` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_review_reports_reporter` FOREIGN KEY (`reporter_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_review_reports_handler` FOREIGN KEY (`handled_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
