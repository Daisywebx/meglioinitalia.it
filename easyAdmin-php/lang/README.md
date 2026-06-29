# i18n Kit (ASP Classico + PHP + JS)
- UI CRUD (`admin/lang/index.php`), API (`admin/lang/api.php`)
- Generatore file (`generator/generate_lang_files.php`): produce JSON+XML
- Helper PHP (`lib/Lang.php`), Helper ASP (`asp/Lang.asp`)
- Endpoint JS (`public/lang_js.php`)
- Config (`config/config.php`), DDL (`sql/schema.sql`)


## Nuovo: Controllo chiavi mancanti
- Tab "Chiavi mancanti" nell'admin per trovare chiavi assenti in una lingua.
- Filtra per lingua base (facoltativa), target, modulo, ricerca.
- Pulsanti: **Crea vuote** o **Clona da base**.


## Esportazioni & Diff
- **Missing CSV**: `action=missing_csv` (stessi filtri di `missing`).
- **Diff**: `action=diff` elenca chiavi con valori diversi tra base e target; `action=diff_csv` esporta.
- **Operazioni selettive**:
  - `bulk_create_selected` (missing) con `items` JSON.
  - `update_from_base_selected` (diff) per allineare solo alcune chiavi.
  - `update_from_base_all` (diff) per allineare tutte quelle filtrate.
