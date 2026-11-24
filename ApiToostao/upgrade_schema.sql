-- Upgrade for a database created from the OLD toostao.sql (MariaDB syntax: IF NOT EXISTS).
-- Safe to run more than once. Back up first.

ALTER TABLE `pluggy_connections`
  ADD COLUMN IF NOT EXISTS `institution_id` varchar(100) DEFAULT NULL AFTER `item_id`,
  ADD COLUMN IF NOT EXISTS `status` varchar(50) DEFAULT NULL AFTER `institution_id`,
  ADD COLUMN IF NOT EXISTS `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp();

-- Fails if duplicated item_id rows exist: remove the duplicates first.
CREATE UNIQUE INDEX IF NOT EXISTS `item_id` ON `pluggy_connections` (`item_id`);

ALTER TABLE `users`
  MODIFY `account_status` tinyint(1) NOT NULL DEFAULT 0,
  MODIFY `account_status_token` varchar(255) NOT NULL DEFAULT '';

CREATE TABLE IF NOT EXISTS `registroslogin` (
  `userID` int(255) NOT NULL,
  `Token` varchar(255) NOT NULL,
  `TokenDataEntry` datetime NOT NULL DEFAULT current_timestamp(),
  KEY `registroslogin_user_id_fk` (`userID`),
  CONSTRAINT `registroslogin_user_id_fk`
    FOREIGN KEY (`userID`) REFERENCES `users` (`id`)
    ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- The live dump has NO foreign key on password_reset_tokens (the repo schema does). If you want it:
-- ALTER TABLE `password_reset_tokens`
--   ADD CONSTRAINT `password_reset_tokens_user_id_fk` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;
-- If registroslogin already exists with the old FK (no cascade), drop and recreate that constraint:
-- ALTER TABLE `registroslogin` DROP FOREIGN KEY `registroslogin_user_id_fk`;
-- ALTER TABLE `registroslogin` ADD CONSTRAINT `registroslogin_user_id_fk` FOREIGN KEY (`userID`) REFERENCES `users` (`id`) ON DELETE CASCADE;
