-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Tempo de geração: 15/10/2026 às 23:29
-- Versão do servidor: 10.4.32-MariaDB
-- Versão do PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Banco de dados: `toostao`
--

-- --------------------------------------------------------

--
-- Estrutura para tabela `account_deletion_tokens`
--

CREATE TABLE `account_deletion_tokens` (
  `id` int(255) NOT NULL,
  `user_id` int(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `expiration_date` date NOT NULL,
  `is_valid` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estrutura para tabela `password_reset_tokens`
--

CREATE TABLE `password_reset_tokens` (
  `id` int(255) NOT NULL,
  `user_id` int(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `expiration_date` timestamp NULL DEFAULT NULL,
  `is_valid` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estrutura para tabela `pluggy_connections`
--

CREATE TABLE `pluggy_connections` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `item_id` varchar(100) NOT NULL,
  `institution_id` varchar(100) DEFAULT NULL,
  `status` varchar(50) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `pluggy_connections`
--

INSERT INTO `pluggy_connections` (`id`, `user_id`, `item_id`, `institution_id`, `status`, `created_at`, `updated_at`) VALUES
(2, 6, '21986b35-529b-44ad-b9ae-0e52cff126d5', NULL, NULL, '2026-07-21 04:09:20', '2026-08-04 21:46:44'),
(3, 7, '65717b0f-47a6-4051-86cf-474b7a54a9b2', NULL, NULL, '2026-08-04 22:23:40', '2026-08-23 13:13:33'),
(4, 7, '12e5c27c-30d4-425c-8290-4e55fa32ccd1', NULL, NULL, '2026-08-25 23:28:39', '2026-08-25 23:28:39'),
(5, 7, '3b560cca-3795-4466-94b6-e59b33813c85', NULL, NULL, '2026-10-12 22:48:58', '2026-10-12 22:48:58');

-- --------------------------------------------------------

--
-- Estrutura para tabela `registroslogin`
--

CREATE TABLE `registroslogin` (
  `userID` int(255) NOT NULL,
  `Token` varchar(255) NOT NULL,
  `TokenDataEntry` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `registroslogin`
--

INSERT INTO `registroslogin` (`userID`, `Token`, `TokenDataEntry`) VALUES
(2, '19d2639275094a287a486cd7c14b0a65', '2026-06-10 00:52:48'),
(2, 'f8cbe7d08aa6f36dbcd8d09adabe36af', '2026-06-10 00:57:41'),
(2, '4b9ddcc1acce991d9210efbbfab7bc4d', '2026-06-10 01:01:20'),
(3, 'cabbb8201e0ce1e1014cb64a47af1792', '2026-06-10 02:11:00'),
(4, 'e639bcea86ee61aa81d80958aedc90cd', '2026-06-10 02:13:25');

-- --------------------------------------------------------

--
-- Estrutura para tabela `users`
--

CREATE TABLE `users` (
  `name` varchar(100) NOT NULL,
  `username` varchar(20) NOT NULL,
  `id` int(11) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `account_status` tinyint(1) NOT NULL DEFAULT 0,
  `account_status_token` varchar(255) NOT NULL DEFAULT ''
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `users`
--

INSERT INTO `users` (`name`, `username`, `id`, `email`, `password_hash`, `account_status`, `account_status_token`) VALUES
('vinicius', 'vini2', 1, 'vini3@gmail.com', '$2y$10$89yD80K89yD80K89yD80K.Lz4QZ1Wz5Xy6Z7W8X9Y0Z1Wz5Xy6Z7W', 1, ''),
('Vinicius Teste', 'viniteste', 2, 'teste@gmail.com', '$2y$10$8QJIDknQwHuoCsZvHTLa1OIXZT.QDxID93TVLspj8MciXV8k5JGAu', 1, ''),
('Vinicius Teste', 'viniteste67', 3, 'vini4@gmail.com', '$2y$10$Lj3z4yFXgZYYyakRGxwzXOvpB1kl7KKdRwr7D1rfFRYuHigwFc3dK', 1, ''),
('Saulo Donha', 'saulitos67', 4, 'saulinhoboy@gmail.com', '$2y$10$EnUqugoJefObRqvqr8A2M.uDc54FvZmHuSCd658pvZxMzir7lnUGa', 1, ''),
('vini13', 'viniSex13', 5, 'viniciusalfinito68@gmail.com', '$2y$10$MOLc5xhfNrAqRySVG15T3u5K9mJMBfej/v04DEfn.McuphQPYvnz.', 1, ''),
('Pedro Honorato de Paula', 'Pedro880', 6, 'honoratopaula880@gmail.com', '$2y$10$OwrsA2NegroZkowzOsItyuhCFOP2RlrdcRopSKr4tVgQJMO6aYnyO', 1, ''),
('Joia', 'joinha', 7, 'joinha@gmail.com', '$2y$10$2oeJNDsyqUAdamKt35y0V.BhxK.yE2cbnOeJt96NHsS87z9uChWn.', 1, '');

--
-- Índices para tabelas despejadas
--

--
-- Índices de tabela `account_deletion_tokens`
--
ALTER TABLE `account_deletion_tokens`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Índices de tabela `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idUser` (`user_id`);

--
-- Índices de tabela `pluggy_connections`
--
ALTER TABLE `pluggy_connections`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `item_id` (`item_id`),
  ADD KEY `pluggy_connections_user_id_fk` (`user_id`);

--
-- Índices de tabela `registroslogin`
--
ALTER TABLE `registroslogin`
  ADD KEY `registroslogin_user_id_fk` (`userID`);

--
-- Índices de tabela `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `NomeDeUsuario` (`username`),
  ADD UNIQUE KEY `Email` (`email`);

--
-- AUTO_INCREMENT para tabelas despejadas
--

--
-- AUTO_INCREMENT de tabela `account_deletion_tokens`
--
ALTER TABLE `account_deletion_tokens`
  MODIFY `id` int(255) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  MODIFY `id` int(255) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `pluggy_connections`
--
ALTER TABLE `pluggy_connections`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de tabela `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- Restrições para tabelas despejadas
--

--
-- Restrições para tabelas `account_deletion_tokens`
--
ALTER TABLE `account_deletion_tokens`
  ADD CONSTRAINT `account_deletion_tokens_user_id_fk` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Restrições para tabelas `pluggy_connections`
--
ALTER TABLE `pluggy_connections`
  ADD CONSTRAINT `pluggy_connections_user_id_fk` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Restrições para tabelas `registroslogin`
--
ALTER TABLE `registroslogin`
  ADD CONSTRAINT `registroslogin_user_id_fk` FOREIGN KEY (`userID`) REFERENCES `users` (`id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
