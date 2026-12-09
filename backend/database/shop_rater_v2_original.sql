-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Dec 07, 2026 at 11:40 AM
-- Server version: 8.4.3
-- PHP Version: 8.3.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `shop_rater_v2`
--

-- --------------------------------------------------------

--
-- Table structure for table `categories`
--

CREATE TABLE `categories` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(100) NOT NULL,
  `slug` varchar(120) NOT NULL,
  `icon` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `categories`
--

INSERT INTO `categories` (`id`, `name`, `slug`, `icon`, `created_at`, `updated_at`) VALUES
(1, 'Coffee Shop', 'coffee-shop', 'coffee', '2026-11-13 02:08:08', '2026-11-13 02:08:08'),
(2, 'Restaurant', 'restaurant', 'utensils', '2026-11-13 02:08:08', '2026-11-13 02:08:08'),
(3, 'Grocery Store', 'grocery-store', 'shopping-basket', '2026-11-13 02:08:08', '2026-11-13 02:08:08'),
(4, 'Bakery', 'bakery', 'croissant', '2026-11-13 02:08:08', '2026-11-13 02:08:08'),
(5, 'Fashion', 'fashion', 'shirt', '2026-11-13 02:08:08', '2026-11-13 02:08:08');

-- --------------------------------------------------------

--
-- Table structure for table `locations`
--

CREATE TABLE `locations` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(150) NOT NULL,
  `type` enum('province','city','district','village') NOT NULL,
  `parent_id` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `locations`
--

INSERT INTO `locations` (`id`, `name`, `type`, `parent_id`, `created_at`) VALUES
(1, 'Jawa Barat', 'province', NULL, '2026-11-13 02:08:09'),
(2, 'Kota Bandung', 'city', 1, '2026-11-13 02:08:09'),
(3, 'Coblong', 'district', 2, '2026-11-13 02:08:09'),
(4, 'Dago', 'village', 3, '2026-11-13 02:08:09');

-- --------------------------------------------------------

--
-- Table structure for table `shops`
--

CREATE TABLE `shops` (
  `id` bigint UNSIGNED NOT NULL,
  `owner_id` bigint UNSIGNED DEFAULT NULL,
  `category_id` bigint UNSIGNED NOT NULL,
  `location_id` bigint UNSIGNED NOT NULL,
  `name` varchar(150) NOT NULL,
  `slug` varchar(180) NOT NULL,
  `description` text,
  `latitude` decimal(10,7) NOT NULL,
  `longitude` decimal(10,7) NOT NULL,
  `status` enum('pending','active','inactive','rejected') NOT NULL DEFAULT 'pending',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `shops`
--

INSERT INTO `shops` (`id`, `owner_id`, `category_id`, `location_id`, `name`, `slug`, `description`, `latitude`, `longitude`, `status`, `created_at`, `updated_at`) VALUES
(1, 2, 1, 4, 'Kopi Senja', 'kopi-senja', 'Coffee shop dengan suasana nyaman untuk bekerja dan bersantai.', -6.8848000, 107.6131000, 'active', '2026-11-13 02:08:09', '2026-11-13 02:08:09'),
(2, 2, 2, 4, 'Warung Nasi Ibu Sari', 'warung-nasi-ibu-sari', 'Menyediakan berbagai masakan rumahan khas Sunda.', -6.8870000, 107.6120000, 'active', '2026-11-13 02:08:09', '2026-11-13 02:08:09'),
(3, 2, 3, 3, 'Toko Berkah', 'toko-berkah', 'Toko kebutuhan sehari-hari dan perlengkapan rumah tangga.', -6.8910000, 107.6100000, 'active', '2026-11-13 02:08:09', '2026-11-13 02:08:09'),
(4, 2, 4, 4, 'Roti Pagi', 'roti-pagi', 'Toko roti dengan berbagai pilihan roti dan pastry.', -6.8830000, 107.6150000, 'active', '2026-11-13 02:08:09', '2026-11-13 02:08:09'),
(5, 2, 5, 3, 'Urban Wear', 'urban-wear', 'Toko pakaian kasual untuk kebutuhan sehari-hari.', -6.8890000, 107.6080000, 'active', '2026-11-13 02:08:09', '2026-11-13 02:08:09');

-- --------------------------------------------------------

--
-- Table structure for table `shop_addresses`
--

CREATE TABLE `shop_addresses` (
  `shop_id` bigint UNSIGNED NOT NULL,
  `street` varchar(255) NOT NULL,
  `postal_code` varchar(20) DEFAULT NULL,
  `country` varchar(100) NOT NULL DEFAULT 'Indonesia'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `shop_addresses`
--

INSERT INTO `shop_addresses` (`shop_id`, `street`, `postal_code`, `country`) VALUES
(1, 'Jl. Ir. H. Juanda No. 100', '40135', 'Indonesia'),
(2, 'Jl. Dago No. 120', '40135', 'Indonesia'),
(3, 'Jl. Tubagus Ismail No. 25', '40134', 'Indonesia'),
(4, 'Jl. Hasanudin No. 15', '40132', 'Indonesia'),
(5, 'Jl. Dipati Ukur No. 80', '40132', 'Indonesia');

-- --------------------------------------------------------

--
-- Table structure for table `shop_contacts`
--

CREATE TABLE `shop_contacts` (
  `shop_id` bigint UNSIGNED NOT NULL,
  `phone` varchar(30) NOT NULL,
  `email` varchar(255) DEFAULT NULL,
  `whatsapp` varchar(30) DEFAULT NULL,
  `website` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `shop_contacts`
--

INSERT INTO `shop_contacts` (`shop_id`, `phone`, `email`, `whatsapp`, `website`) VALUES
(1, '081234567801', 'kopisenja@example.com', '081234567801', 'https://example.com/kopi-senja'),
(2, '081234567802', 'ib sari@example.com', '081234567802', NULL),
(3, '081234567803', 'tokoberkah@example.com', '081234567803', NULL),
(4, '081234567804', 'rotipagi@example.com', '081234567804', 'https://example.com/roti-pagi'),
(5, '081234567805', 'urbanwear@example.com', '081234567805', 'https://example.com/urban-wear');

-- --------------------------------------------------------

--
-- Table structure for table `shop_images`
--

CREATE TABLE `shop_images` (
  `id` bigint UNSIGNED NOT NULL,
  `shop_id` bigint UNSIGNED NOT NULL,
  `url` varchar(500) NOT NULL,
  `alt` varchar(255) DEFAULT NULL,
  `is_primary` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `shop_images`
--

INSERT INTO `shop_images` (`id`, `shop_id`, `url`, `alt`, `is_primary`, `created_at`) VALUES
(1, 1, 'https://placehold.co/800x600?text=Kopi+Senja', 'Kopi Senja', 1, '2026-11-13 02:08:09'),
(2, 2, 'https://placehold.co/800x600?text=Warung+Nasi', 'Warung Nasi Ibu Sari', 1, '2026-11-13 02:08:09'),
(3, 3, 'https://placehold.co/800x600?text=Toko+Berkah', 'Toko Berkah', 1, '2026-11-13 02:08:09'),
(4, 4, 'https://placehold.co/800x600?text=Roti+Pagi', 'Roti Pagi', 1, '2026-11-13 02:08:09'),
(5, 5, 'https://placehold.co/800x600?text=Urban+Wear', 'Urban Wear', 1, '2026-11-13 02:08:09');

-- --------------------------------------------------------

--
-- Table structure for table `shop_operating_hours`
--

CREATE TABLE `shop_operating_hours` (
  `id` bigint UNSIGNED NOT NULL,
  `shop_id` bigint UNSIGNED NOT NULL,
  `day_of_week` tinyint UNSIGNED NOT NULL,
  `open_time` time DEFAULT NULL,
  `close_time` time DEFAULT NULL,
  `is_closed` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `shop_operating_hours`
--

INSERT INTO `shop_operating_hours` (`id`, `shop_id`, `day_of_week`, `open_time`, `close_time`, `is_closed`, `created_at`) VALUES
(1, 1, 0, '08:00:00', '22:00:00', 0, '2026-11-13 02:08:09'),
(2, 1, 1, '08:00:00', '22:00:00', 0, '2026-11-13 02:08:09'),
(3, 1, 2, '08:00:00', '22:00:00', 0, '2026-11-13 02:08:09'),
(4, 1, 3, '08:00:00', '22:00:00', 0, '2026-11-13 02:08:09'),
(5, 1, 4, '08:00:00', '22:00:00', 0, '2026-11-13 02:08:09'),
(6, 1, 5, '08:00:00', '23:00:00', 0, '2026-11-13 02:08:09'),
(7, 1, 6, '08:00:00', '23:00:00', 0, '2026-11-13 02:08:09'),
(8, 2, 0, '09:00:00', '21:00:00', 0, '2026-11-13 02:08:09'),
(9, 2, 1, '09:00:00', '21:00:00', 0, '2026-11-13 02:08:09'),
(10, 2, 2, '09:00:00', '21:00:00', 0, '2026-11-13 02:08:09'),
(11, 2, 3, '09:00:00', '21:00:00', 0, '2026-11-13 02:08:09'),
(12, 2, 4, '09:00:00', '21:00:00', 0, '2026-11-13 02:08:09'),
(13, 2, 5, '09:00:00', '21:00:00', 0, '2026-11-13 02:08:09'),
(14, 2, 6, '09:00:00', '21:00:00', 0, '2026-11-13 02:08:09'),
(15, 3, 0, '07:00:00', '20:00:00', 0, '2026-11-13 02:08:09'),
(16, 3, 1, '07:00:00', '20:00:00', 0, '2026-11-13 02:08:09'),
(17, 3, 2, '07:00:00', '20:00:00', 0, '2026-11-13 02:08:09'),
(18, 3, 3, '07:00:00', '20:00:00', 0, '2026-11-13 02:08:09'),
(19, 3, 4, '07:00:00', '20:00:00', 0, '2026-11-13 02:08:09'),
(20, 3, 5, '07:00:00', '20:00:00', 0, '2026-11-13 02:08:09'),
(21, 3, 6, '07:00:00', '20:00:00', 0, '2026-11-13 02:08:09'),
(22, 4, 0, '06:00:00', '18:00:00', 0, '2026-11-13 02:08:09'),
(23, 4, 1, '06:00:00', '18:00:00', 0, '2026-11-13 02:08:09'),
(24, 4, 2, '06:00:00', '18:00:00', 0, '2026-11-13 02:08:09'),
(25, 4, 3, '06:00:00', '18:00:00', 0, '2026-11-13 02:08:09'),
(26, 4, 4, '06:00:00', '18:00:00', 0, '2026-11-13 02:08:09'),
(27, 4, 5, '06:00:00', '18:00:00', 0, '2026-11-13 02:08:09'),
(28, 4, 6, '06:00:00', '18:00:00', 0, '2026-11-13 02:08:09'),
(29, 5, 0, '10:00:00', '21:00:00', 0, '2026-11-13 02:08:09'),
(30, 5, 1, '10:00:00', '21:00:00', 0, '2026-11-13 02:08:09'),
(31, 5, 2, '10:00:00', '21:00:00', 0, '2026-11-13 02:08:09'),
(32, 5, 3, '10:00:00', '21:00:00', 0, '2026-11-13 02:08:09'),
(33, 5, 4, '10:00:00', '21:00:00', 0, '2026-11-13 02:08:09'),
(34, 5, 5, '10:00:00', '21:00:00', 0, '2026-11-13 02:08:09'),
(35, 5, 6, '10:00:00', '21:00:00', 0, '2026-11-13 02:08:09');

-- --------------------------------------------------------

--
-- Table structure for table `shop_reviews`
--

CREATE TABLE `shop_reviews` (
  `id` bigint UNSIGNED NOT NULL,
  `shop_id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `rating` tinyint UNSIGNED NOT NULL,
  `comment` text,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `shop_reviews`
--

INSERT INTO `shop_reviews` (`id`, `shop_id`, `user_id`, `rating`, `comment`, `created_at`, `updated_at`) VALUES
(1, 1, 3, 5, 'Tempat nyaman dan kopi enak.', '2026-11-13 02:08:09', '2026-11-13 02:08:09'),
(2, 2, 3, 4, 'Masakan rumahan dengan harga terjangkau.', '2026-11-13 02:08:09', '2026-11-13 02:08:09'),
(3, 3, 3, 4, 'Barang cukup lengkap dan pelayanan baik.', '2026-11-13 02:08:09', '2026-11-13 02:08:09'),
(4, 4, 3, 5, 'Roti fresh dan rasanya enak.', '2026-11-13 02:08:09', '2026-11-13 02:08:09'),
(5, 5, 3, 4, 'Pilihan pakaian cukup beragam.', '2026-11-13 02:08:09', '2026-11-13 02:08:09');

-- --------------------------------------------------------

--
-- Table structure for table `shop_social_media`
--

CREATE TABLE `shop_social_media` (
  `shop_id` bigint UNSIGNED NOT NULL,
  `instagram` varchar(255) DEFAULT NULL,
  `facebook` varchar(255) DEFAULT NULL,
  `tiktok` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `shop_social_media`
--

INSERT INTO `shop_social_media` (`shop_id`, `instagram`, `facebook`, `tiktok`) VALUES
(1, 'https://instagram.com/kopisenja', NULL, 'https://tiktok.com/@kopisenja'),
(2, 'https://instagram.com/warungib sari', NULL, NULL),
(3, 'https://instagram.com/tokoberkah', NULL, NULL),
(4, 'https://instagram.com/rotipagi', NULL, 'https://tiktok.com/@rotipagi'),
(5, 'https://instagram.com/urbanwear', 'https://facebook.com/urbanwear', 'https://tiktok.com/@urbanwear');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(150) NOT NULL,
  `email` varchar(255) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `role` enum('admin','owner','customer') NOT NULL DEFAULT 'customer',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `password_hash`, `role`, `created_at`, `updated_at`) VALUES
(1, 'Administrator', 'admin@example.com', 'DUMMY_HASH_ADMIN', 'admin', '2026-11-13 02:08:08', '2026-11-13 02:08:08'),
(2, 'Budi Santoso', 'budi@example.com', 'DUMMY_HASH_BUDI', 'owner', '2026-11-13 02:08:08', '2026-11-13 02:08:08'),
(3, 'Andi Pratama', 'andi@example.com', 'DUMMY_HASH_ANDI', 'customer', '2026-11-13 02:08:08', '2026-11-13 02:08:08');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_categories_slug` (`slug`);

--
-- Indexes for table `locations`
--
ALTER TABLE `locations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_locations_parent` (`parent_id`);

--
-- Indexes for table `shops`
--
ALTER TABLE `shops`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_shops_slug` (`slug`),
  ADD KEY `idx_shops_owner` (`owner_id`),
  ADD KEY `idx_shops_category` (`category_id`),
  ADD KEY `idx_shops_location` (`location_id`),
  ADD KEY `idx_shops_coordinates` (`latitude`,`longitude`),
  ADD KEY `idx_shops_status` (`status`);

--
-- Indexes for table `shop_addresses`
--
ALTER TABLE `shop_addresses`
  ADD PRIMARY KEY (`shop_id`);

--
-- Indexes for table `shop_contacts`
--
ALTER TABLE `shop_contacts`
  ADD PRIMARY KEY (`shop_id`);

--
-- Indexes for table `shop_images`
--
ALTER TABLE `shop_images`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_shop_images_shop` (`shop_id`);

--
-- Indexes for table `shop_operating_hours`
--
ALTER TABLE `shop_operating_hours`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_shop_day` (`shop_id`,`day_of_week`);

--
-- Indexes for table `shop_reviews`
--
ALTER TABLE `shop_reviews`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_shop_user_review` (`shop_id`,`user_id`),
  ADD KEY `idx_shop_reviews_user` (`user_id`);

--
-- Indexes for table `shop_social_media`
--
ALTER TABLE `shop_social_media`
  ADD PRIMARY KEY (`shop_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_users_email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `categories`
--
ALTER TABLE `categories`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `locations`
--
ALTER TABLE `locations`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `shops`
--
ALTER TABLE `shops`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `shop_images`
--
ALTER TABLE `shop_images`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `shop_operating_hours`
--
ALTER TABLE `shop_operating_hours`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=36;

--
-- AUTO_INCREMENT for table `shop_reviews`
--
ALTER TABLE `shop_reviews`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `locations`
--
ALTER TABLE `locations`
  ADD CONSTRAINT `fk_locations_parent` FOREIGN KEY (`parent_id`) REFERENCES `locations` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `shops`
--
ALTER TABLE `shops`
  ADD CONSTRAINT `fk_shops_category` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`),
  ADD CONSTRAINT `fk_shops_location` FOREIGN KEY (`location_id`) REFERENCES `locations` (`id`),
  ADD CONSTRAINT `fk_shops_owner` FOREIGN KEY (`owner_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `shop_addresses`
--
ALTER TABLE `shop_addresses`
  ADD CONSTRAINT `fk_shop_addresses_shop` FOREIGN KEY (`shop_id`) REFERENCES `shops` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `shop_contacts`
--
ALTER TABLE `shop_contacts`
  ADD CONSTRAINT `fk_shop_contacts_shop` FOREIGN KEY (`shop_id`) REFERENCES `shops` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `shop_images`
--
ALTER TABLE `shop_images`
  ADD CONSTRAINT `fk_shop_images_shop` FOREIGN KEY (`shop_id`) REFERENCES `shops` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `shop_operating_hours`
--
ALTER TABLE `shop_operating_hours`
  ADD CONSTRAINT `fk_shop_operating_hours_shop` FOREIGN KEY (`shop_id`) REFERENCES `shops` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `shop_reviews`
--
ALTER TABLE `shop_reviews`
  ADD CONSTRAINT `fk_shop_reviews_shop` FOREIGN KEY (`shop_id`) REFERENCES `shops` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_shop_reviews_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `shop_social_media`
--
ALTER TABLE `shop_social_media`
  ADD CONSTRAINT `fk_shop_social_media_shop` FOREIGN KEY (`shop_id`) REFERENCES `shops` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
