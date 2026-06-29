-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Creato il: Feb 16, 2026 alle 18:29
-- Versione del server: 5.7.37-log
-- Versione PHP: 8.4.14

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `fish`
--

--
-- Dump dei dati per la tabella `users_permissions`
--

INSERT INTO `users_permissions` (`id`, `name`, `description`) VALUES
(1, 'read_carico', 'Lettura Carico'),
(2, 'read_scarico', 'Lettura Scarico'),
(3, 'read_inventario', 'Lettura Inventario'),
(4, 'read_magazzino', 'Lettura Magazzino'),
(5, 'edit_carico', 'Modifica Operazione di Carico'),
(6, 'edit_scarico', 'Modifica Operazione di Scarico'),
(7, 'edit_inventario', 'Modifica Inventario'),
(8, 'edit_magazzino', 'Modifica Magazzino'),
(9, 'create_carico', 'Creazione Operazione di Carico'),
(10, 'create_scarico', 'Creazione Operazione di Scarico'),
(11, 'create_inventario', 'Creazione Operazione d\'Inventario'),
(13, 'read_permessi', 'Lettura dei Permessi'),
(14, 'edit_permessi', 'Modifica dei Permessi'),
(15, 'create_permessi', 'Creazione nuovi Permessi');

--
-- Dump dei dati per la tabella `users_roles`
--

INSERT INTO `users_roles` (`id`, `name`, `weight`) VALUES
(1, 'webmaster', 100),
(2, 'admin', 90),
(3, 'operatore', 75);

--
-- Dump dei dati per la tabella `users_rolexperm`
--

INSERT INTO `users_rolexperm` (`role_id`, `permission_id`) VALUES
(1, 1),
(1, 2),
(1, 3),
(1, 4),
(1, 5),
(1, 6),
(1, 7),
(1, 8),
(3, 1),
(3, 2),
(3, 3),
(3, 4),
(2, 1),
(2, 2),
(2, 3),
(2, 4),
(2, 5),
(2, 6),
(2, 7),
(2, 8),
(3, 6),
(1, 10),
(2, 10),
(3, 10),
(1, 9),
(1, 11),
(1, 12),
(2, 9),
(2, 11),
(2, 12),
(2, 13),
(2, 14),
(2, 15),
(1, 13),
(1, 14),
(1, 15);

--
-- Dump dei dati per la tabella `users_userxrole`
--

INSERT INTO `users_userxrole` (`user_id`, `role_id`) VALUES
(6, 2),
(1, 1),
(33612, 3),
(33613, 3),
(33614, 3),
(33615, 3),
(33616, 3),
(33617, 3),
(33612, 2);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
