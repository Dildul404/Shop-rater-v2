-- Rating wajib 1-5 (butuh MySQL 8.0.16+). Data dummy lama (rating 4 dan 5) sudah memenuhi aturan ini.
ALTER TABLE `shop_reviews`
  ADD CONSTRAINT `chk_shop_reviews_rating` CHECK (`rating` BETWEEN 1 AND 5);
