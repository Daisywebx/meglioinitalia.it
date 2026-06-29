-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Creato il: Mar 07, 2024 alle 10:02
-- Versione del server: 5.7.37-log
-- Versione PHP: 8.2.6

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `mitalia`
--

-- --------------------------------------------------------

--
-- Struttura della tabella `seo_criteri`
--

CREATE TABLE `seo_criteri` (
  `CriterioID` mediumint(9) NOT NULL,
  `CriterioNome` varchar(150) NOT NULL,
  `CriterioPeso` tinyint(4) NOT NULL DEFAULT '1',
  `CriterioLang` tinyint(4) NOT NULL DEFAULT '1',
  `PresetID` mediumint(9) NOT NULL DEFAULT '0',
  `AnagraficaID` mediumint(9) NOT NULL DEFAULT '0',
  `CriterioDataUpd` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00' ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- --------------------------------------------------------

--
-- Struttura della tabella `seo_incipit`
--

CREATE TABLE `seo_incipit` (
  `IncipitID` mediumint(9) NOT NULL,
  `PresetID` mediumint(9) NOT NULL DEFAULT '0',
  `IncipitTesto` varchar(150) NOT NULL,
  `IncipitLang` smallint(6) NOT NULL DEFAULT '1',
  `AnagraficaID` mediumint(9) NOT NULL DEFAULT '0',
  `IncipitDataUpd` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00' ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- --------------------------------------------------------

--
-- Struttura della tabella `seo_modulo`
--

CREATE TABLE `seo_modulo` (
  `CriterioModuloID` int(11) NOT NULL,
  `ModuloID` int(11) NOT NULL,
  `CriterioID` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- --------------------------------------------------------

--
-- Struttura della tabella `seo_preset`
--

CREATE TABLE `seo_preset` (
  `PresetID` int(11) NOT NULL,
  `PresetNome` varchar(150) NOT NULL,
  `PresetList` smallint(6) NOT NULL DEFAULT '9999',
  `PresetLang` tinyint(4) NOT NULL DEFAULT '1',
  `AnagraficaID` mediumint(9) NOT NULL DEFAULT '0',
  `PresetDataUpd` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00' ON UPDATE CURRENT_TIMESTAMP,
  `FiltroPreset` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- --------------------------------------------------------

--
-- Struttura della tabella `seo_rimozioni`
--

CREATE TABLE `seo_rimozioni` (
  `id_termine` int(11) NOT NULL,
  `termine` varchar(200) NOT NULL,
  `PresetID` mediumint(9) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- --------------------------------------------------------

--
-- Struttura della tabella `seo_rimozionidefault`
--

CREATE TABLE `seo_rimozionidefault` (
  `id_stringa` int(11) NOT NULL,
  `stringa` varchar(200) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- --------------------------------------------------------

--
-- Struttura della tabella `seo_sostituzioni`
--

CREATE TABLE `seo_sostituzioni` (
  `id_eccezione` int(11) NOT NULL,
  `eccezione` varchar(200) NOT NULL,
  `res_eccezione` varchar(200) NOT NULL,
  `PresetID` mediumint(9) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

--
-- Indici per le tabelle scaricate
--

--
-- Indici per le tabelle `seo_criteri`
--
ALTER TABLE `seo_criteri`
  ADD PRIMARY KEY (`CriterioID`),
  ADD UNIQUE KEY `CriterioNome` (`CriterioNome`,`PresetID`,`CriterioLang`),
  ADD KEY `PresetID` (`PresetID`);

--
-- Indici per le tabelle `seo_incipit`
--
ALTER TABLE `seo_incipit`
  ADD PRIMARY KEY (`IncipitID`);

--
-- Indici per le tabelle `seo_modulo`
--
ALTER TABLE `seo_modulo`
  ADD PRIMARY KEY (`CriterioModuloID`),
  ADD KEY `ModuloID` (`ModuloID`),
  ADD KEY `CriterioID` (`CriterioID`);

--
-- Indici per le tabelle `seo_preset`
--
ALTER TABLE `seo_preset`
  ADD PRIMARY KEY (`PresetID`),
  ADD KEY `PresetNome` (`PresetNome`),
  ADD KEY `PresetList` (`PresetList`),
  ADD KEY `FiltroPreset` (`FiltroPreset`);

--
-- Indici per le tabelle `seo_rimozioni`
--
ALTER TABLE `seo_rimozioni`
  ADD PRIMARY KEY (`id_termine`),
  ADD UNIQUE KEY `termine` (`termine`,`PresetID`) USING BTREE;

--
-- Indici per le tabelle `seo_rimozionidefault`
--
ALTER TABLE `seo_rimozionidefault`
  ADD PRIMARY KEY (`id_stringa`);

--
-- Indici per le tabelle `seo_sostituzioni`
--
ALTER TABLE `seo_sostituzioni`
  ADD PRIMARY KEY (`id_eccezione`),
  ADD UNIQUE KEY `res_eccezione` (`res_eccezione`,`PresetID`) USING BTREE;

--
-- AUTO_INCREMENT per le tabelle scaricate
--

--
-- AUTO_INCREMENT per la tabella `seo_criteri`
--
ALTER TABLE `seo_criteri`
  MODIFY `CriterioID` mediumint(9) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `seo_incipit`
--
ALTER TABLE `seo_incipit`
  MODIFY `IncipitID` mediumint(9) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `seo_modulo`
--
ALTER TABLE `seo_modulo`
  MODIFY `CriterioModuloID` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `seo_preset`
--
ALTER TABLE `seo_preset`
  MODIFY `PresetID` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `seo_rimozioni`
--
ALTER TABLE `seo_rimozioni`
  MODIFY `id_termine` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `seo_rimozionidefault`
--
ALTER TABLE `seo_rimozionidefault`
  MODIFY `id_stringa` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT per la tabella `seo_sostituzioni`
--
ALTER TABLE `seo_sostituzioni`
  MODIFY `id_eccezione` int(11) NOT NULL AUTO_INCREMENT;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
