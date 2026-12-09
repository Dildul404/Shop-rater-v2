-- Mengisi kolom BARU avg_rating & review_count dari review yang sudah ada.
-- Hanya dua kolom baru yang ditulis; updated_at sengaja diset ke nilainya sendiri
-- agar ON UPDATE CURRENT_TIMESTAMP tidak mengubah data lama.
UPDATE `shops` s
LEFT JOIN (
  SELECT `shop_id`, ROUND(AVG(`rating`), 2) AS avg_rating, COUNT(*) AS review_count
  FROM `shop_reviews`
  WHERE `status` = 'published'
  GROUP BY `shop_id`
) r ON r.`shop_id` = s.`id`
SET s.`avg_rating` = COALESCE(r.avg_rating, 0),
    s.`review_count` = COALESCE(r.review_count, 0),
    s.`updated_at` = s.`updated_at`;
