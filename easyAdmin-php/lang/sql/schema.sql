CREATE TABLE IF NOT EXISTS `cnflang` (
  `ID` INT NOT NULL AUTO_INCREMENT,
  `chiave` VARCHAR(120) NOT NULL,
  `valore` TEXT NOT NULL,
  `lang` VARCHAR(10) NOT NULL,
  `moduloID` INT NOT NULL DEFAULT 0,
  PRIMARY KEY (`ID`),
  UNIQUE KEY `uniq_key_lang_mod` (`chiave`,`lang`,`moduloID`),
  KEY `idx_lang` (`lang`),
  KEY `idx_chiave` (`chiave`),
  KEY `idx_modulo` (`moduloID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;


ALTER TABLE `cnflang`
  ADD UNIQUE KEY `uniq_key_lang_mod` (`chiave`,`lang`,`moduloID`),
  ADD KEY `idx_lang` (`lang`),
  ADD KEY `idx_chiave` (`chiave`),
  ADD KEY `idx_modulo` (`moduloID`);