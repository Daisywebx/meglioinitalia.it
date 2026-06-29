<?php

namespace App\Repositories\Commerce;

use App\Core\Db\DbPdo;

/**
 * Repository per la gestione della persistenza degli ordini.
 * Si occupa di interfacciare la logica di business con le tabelle 'comordine', 
 * 'comordinerighe' e 'anagrafica'.
 */
class OrdineRepo
{
    /**
     * @param DbPdo $Db Istanza del wrapper PDO per l'esecuzione delle query.
     */
    public function __construct(protected DbPdo $Db) {}

    /**
     * Recupera i dati di testata di un ordine e il tipo utente associato.
     * * @param int $id Identificativo univoco dell'ordine.
     * @return array Dati dell'ordine o array vuoto se non trovato.
     */
    public function getOrdineById(int $id): array
    {
        $sql = "SELECT com.*, anag.TipoUtente 
                FROM comordine com
                JOIN anagrafica anag ON anag.AnagraficaID = com.OrdAnagraficaID 
                WHERE com.OrdineID = ?";

        // Restituisce il primo elemento del set di risultati
        return $this->Db->get($sql, [$id])[0] ?? [];
    }

    /**
     * Recupera tutte le righe associate a un determinato ordine.
     * * @param int $id ID dell'ordine.
     * @return array Elenco delle righe d'ordine.
     */
    public function getRigheOrdine(int $id): array
    {
        $sql = "SELECT * FROM comordinerighe WHERE OrdineID = ?";
        return $this->Db->get($sql, [$id]) ?? [];
    }

    /**
     * Recupera i dettagli tecnici dei prodotti inclusi in un ordine tramite LEFT JOIN.
     * * @param int $id ID dell'ordine.
     * @return array Elenco dei prodotti trovati.
     */
    public function getProdottiInOrdine(int $id): array
    {
        $sql = "SELECT p.* FROM catprodotti p
                LEFT JOIN comordinerighe comr ON p.ProdottoID = comr.OrdProdottoID 
                WHERE comr.OrdineID = ?";
        return $this->Db->get($sql, [$id]) ?? [];
    }

    /**
     * Aggiorna i campi di una specifica riga d'ordine.
     * * @param int $ordineId ID dell'ordine di riferimento.
     * @param int $prodId ID del prodotto nella riga.
     * @param array $data Array associativo ['colonna' => 'valore'].
     */
    public function updateRiga(int $ordineId, int $prodId, array $data): void
    {
        $set = $this->prepareFields($data);
        $sql = "UPDATE comordinerighe SET $set WHERE OrdineID = :oid AND OrdProdottoID = :pid";

        // Merge dei dati da aggiornare con i parametri della clausola WHERE
        $this->Db->execute($sql, array_merge($data, ['oid' => $ordineId, 'pid' => $prodId]));
    }

    /**
     * Aggiorna i dati della testata dell'ordine (es. stato, totale, note).
     * * @param int $ordineId ID dell'ordine.
     * @param array $data Array associativo con i campi da modificare.
     */
    public function updateTestata(int $ordineId, array $data): void
    {
        $set = $this->prepareFields($data);
        $sql = "UPDATE comordine SET $set WHERE OrdineID = :oid";

        $this->Db->execute($sql, array_merge($data, ['oid' => $ordineId]));
    }

    /**
     * Trasforma le chiavi di un array in una stringa SET per query SQL (es: "campo = :campo").
     * * @param array $fields Array associativo dei campi.
     * @return string Stringa formattata per SQL.
     */
    private function prepareFields(array $fields): string
    {
        // Nota: Assicurarsi che le chiavi di $fields siano validate contro una whitelist
        return implode(", ", array_map(fn($k) => "$k = :$k", array_keys($fields)));
    }

    // --- Metodi per la gestione delle transazioni (Proxy verso DbPdo) ---

    public function beginTransaction(): void
    {
        $this->Db->beginTransaction();
    }

    public function commit()
    {
        return $this->Db->commit();
    }

    public function rollBack(): void
    {
        $this->Db->rollBack();
    }

    public function inTransaction(): bool
    {
        return $this->Db->inTransaction();
    }
}
