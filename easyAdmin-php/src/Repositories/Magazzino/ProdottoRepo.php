<?php

namespace App\Repositories\Magazzino;

use App\Core\Db\DbPdo;

/**
 * Classe ProdottoRepo
 * * Gestisce esclusivamente lo strato di persistenza dei dati per l'entità Prodotto.
 * Contiene le query SQL e l'interazione diretta con il database tramite l'oggetto DbPdo.
 */
class ProdottoRepo
{
    /**
     * @param DbPdo $Db Istanza del core per l'esecuzione delle query PDO
     */
    public function __construct(protected DbPdo $Db) {}

    /**
     * Esegue una query complessa per recuperare i dettagli di un prodotto.
     * Include i dati della scheda tecnica e i dettagli dell'IVA tramite JOIN.
     * * @param int $prodId ID del prodotto
     * @return array Risultato della query o array vuoto se non trovato
     */
    public function findById(int $prodId): array
    {
        $query = 'SELECT cp.ProdottoID, cp.ProdCod, cp.ProdNome_it, cp.ProdCodEAN, cp.ProdPrezzo, cp.ProdMinOrd, 
                         catschede.SchTxt1, listiva.IVAperc, listiva.IVAeti 
                  FROM catprodotti cp
                  LEFT JOIN catschede ON cp.SchedaID = catschede.SchedaID 
                  LEFT JOIN listiva ON cp.ProdIvaID = listiva.ID
                  WHERE cp.ProdottoID = :prodottoid';

        // Viene restituito il primo elemento del set di risultati ([0]) o un array vuoto
        return $this->Db->get($query, ['prodottoid' => $prodId])[0] ?? [];
    }

    /**
     * Aggiorna dinamicamente i campi di giacenza (Online e/o Magazzino) nel database.
     * Utilizza i segnaposti (?) per i parametri per prevenire SQL Injection.
     * * @param int $prodId ID del prodotto
     * @param int $qta Valore numerico della variazione
     * @param string $segno Operatore matematico ('+' o '-')
     * @param bool $canEditOnline Flag per aggiornamento ProdGiacenza
     * @param bool $canEditMag Flag per aggiornamento ProdGiacenzaMag
     * @return int Numero di righe colpite dall'aggiornamento
     */
    public function updateGiacenza(int $prodId, int $qta, string $segno, bool $canEditOnline, bool $canEditMag): int
    {
        $fields = [];
        $params = [];

        // Costruzione dinamica dei campi da aggiornare
        if ($canEditOnline) {
            $fields[] = "ProdGiacenza = ProdGiacenza $segno ?";
            $params[] = $qta;
        }

        if ($canEditMag) {
            $fields[] = "ProdGiacenzaMag = ProdGiacenzaMag $segno ?";
            $params[] = $qta;
        }

        $query = "UPDATE catprodotti SET " . implode(', ', $fields) . " 
                  WHERE ProdGiacenzaVerifica = ? AND ProdottoID = ?";

        // Parametri fissi per la clausola WHERE
        $params[] = '1'; // Indica che il prodotto richiede gestione giacenza
        $params[] = $prodId;

        return $this->Db->execute($query, $params);
    }

    /**
     * Recupera lo storico degli ordini legati a un prodotto.
     * * @param int $prodottoId
     * @param string $dataDa Limite temporale inferiore
     * @return array Insieme dei risultati (ID Ordine, Stato, Quantità, etc.)
     */
    public function getOrdiniByProdotto(int $prodottoId, string $dataDa): array
    {
        $query = "SELECT c.OrdineID, c.OrdData, c.LavorazioneID, CONCAT_WS(' ', a.Nome, a.Cognome) as NomeCognome, 
                         a.Azienda, c.OrdAnagraficaID, c.OrdStatus, lords.StatusEti_it as StatusNome, cr.OrdRQuantita 
                  FROM `comordine` c 
                  LEFT JOIN `comordinerighe` cr ON c.OrdineID = cr.OrdineID 
                  LEFT JOIN anagrafica a ON a.AnagraficaID = c.OrdAnagraficaID 
                  LEFT JOIN listordinistatus lords ON c.OrdStatus = lords.StatusID 
                  WHERE cr.OrdProdottoID = :prodottoid AND c.OrdData >= :data 
                  ORDER BY c.OrdData DESC";

        return $this->Db->get($query, ["prodottoid" => $prodottoId, "data" => $dataDa]);
    }
}
