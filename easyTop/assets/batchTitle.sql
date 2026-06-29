-- Aggiungo il Titolo come primo criterio in Keywords

UPDATE pages SET Keywords_it = CONCAT_WS(" | ", Titolo_it , Keywords_it) WHERE Keywords_it != ""
UPDATE catschede SET SchKeywords_it = CONCAT_WS(" | ", SchNome_it , SchKeywords_it) WHERE SchKeywords_it != ""
UPDATE portale SET PoKeywords = CONCAT_WS(" | ", PoAzienda , PoKeywords) WHERE PoKeywords != ""