-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Tempo de geração: 01/10/2026 às 22:08
-- Versão do servidor: 10.4.32-MariaDB
-- Versão do PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";

--
-- Banco de dados: `toostao`
--

-- --------------------------------------------------------

--
-- Estrutura para tabela `changepassword`
--

CREATE TABLE `changepassword` (
  `ID` int(255) NOT NULL,
  `userID` int(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `creationDate` timestamp NOT NULL DEFAULT current_timestamp(),
  `expirationDate` timestamp NULL DEFAULT NULL,
  `isValid` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estrutura para tabela `conexoes_pluggy`
--

CREATE TABLE `conexoes_pluggy` (
  `Id` int(11) NOT NULL,
  `idPluggy` int(11) NOT NULL,
  `item_id` varchar(100) NOT NULL,
  `criado_em` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estrutura para tabela `deleteaccount`
--

CREATE TABLE `deleteaccount` (
  `ID` int(255) NOT NULL,
  `userID` int(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `expirationDate` date NOT NULL,
  `isValid` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estrutura para tabela `users`
--

CREATE TABLE `users` (
  `Nome` varchar(100) NOT NULL,
  `NomeDeUsuario` varchar(20) NOT NULL,
  `ID` int(11) NOT NULL,
  `Email` varchar(100) NOT NULL,
  `Senha` varchar(255) NOT NULL,
  `StatusDaConta` tinyint(25) NOT NULL DEFAULT 0,
  `StatusDaContaToken` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `users`
--

--
-- Índices para tabelas despejadas
--

--
-- Índices de tabela `changepassword`
--

ALTER TABLE `changepassword`
  ADD PRIMARY KEY (`ID`),
  ADD KEY `idUser` (`userID`);

--
-- Índices de tabela `conexoes_pluggy`
--

ALTER TABLE `conexoes_pluggy`
  ADD PRIMARY KEY (`Id`);

--
-- Índices de tabela `deleteaccount`
--

ALTER TABLE `deleteaccount`
  ADD PRIMARY KEY (`ID`),
  ADD KEY `userID` (`userID`);

--
-- Índices de tabela `users`
--

ALTER TABLE `users`
  ADD PRIMARY KEY (`ID`),
  ADD UNIQUE KEY `NomeDeUsuario` (`NomeDeUsuario`),
  ADD UNIQUE KEY `Email` (`Email`);

--
-- AUTO_INCREMENT para tabelas despejadas
--

--
-- AUTO_INCREMENT de tabela `changepassword`
--

ALTER TABLE `changepassword`
  MODIFY `ID` int(255) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1;

--
-- AUTO_INCREMENT de tabela `conexoes_pluggy`
--

ALTER TABLE `conexoes_pluggy`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `deleteaccount`
--

ALTER TABLE `deleteaccount`
  MODIFY `ID` int(255) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1;

--
-- AUTO_INCREMENT de tabela `users`
--
ALTER TABLE `users`
  MODIFY `ID` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1;

--
-- Restrições para tabelas despejadas
--

--
-- Restrições para tabelas `changepassword`
--

ALTER TABLE `changepassword` 
 ADD CONSTRAINT `changepassword_ibfk_1` FOREIGN KEY (`userID`) REFERENCES `users`(`ID`) 
 ON DELETE CASCADE ON UPDATE RESTRICT;

--
-- Restrições para tabelas `deleteaccount`
--

ALTER TABLE `deleteaccount` 
  ADD CONSTRAINT `deleteaccount_ibfk_1` FOREIGN KEY (`userID`) REFERENCES `users`(`ID`) 
  ON DELETE CASCADE ON UPDATE RESTRICT;

-- Commit
COMMIT;