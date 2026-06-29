<?php

namespace App\Services\Commerce;

use App\Repositories\Commerce\OrdineRepo;
use App\Services\Commerce\CalcoliService;
use App\Services\Magazzino\ProdottoService;

/**
 * Service Layer per la gestione della logica di business degli Ordini.
 * Estende CalcoliService per le operazioni matematiche di scorporo e arrotondamento.
 */
class OrdineService extends CalcoliService
{
    // Costanti di stato per evitare "magic numbers" nel codice
    private const STATUS_PAGATO = 3;
    private const STATUS_RESPINTO_CANCELLATO = 7;
    private const STATUS_CONFEZIONATO = 12;

    /** @var int Peso minimo per considerare un utente come commerciale/all'ingrosso */
    private const PESO_VIP = 50;

    /** @var array Dati della testata ordine (tabella comordine) */
    public array $datiOrdine = [];

    /** @var array Elenco delle righe associate all'ordine (tabella comordinerighe) */
    public array $righeOrdine = [];

    /** @var array Dati anagrafici dei prodotti presenti nell'ordine (tabella catprodotti) */
    public array $prodottiOrdine = [];

    /**
     * @param OrdineRepo $repo Repository per l'accesso diretto ai dati
     */
    public function __construct(
        protected OrdineRepo $repo
    ) {}

    /**
     * Carica l'intero stato dell'ordine in memoria.
     * * @param int $ordineId
     * @return self Fluent interface
     */
    public function load(int $ordineId): self
    {
        $this->datiOrdine = $this->repo->getOrdineById($ordineId);
        $this->righeOrdine = $this->repo->getRigheOrdine($ordineId);
        $this->prodottiOrdine = $this->repo->getProdottiInOrdine($ordineId);

        return $this;
    }

    /**
     * Aggiorna una singola riga d'ordine, gestisce la giacenza e ricalcola i totali.
     * * @param ProdottoService $ProdService Servizio per movimentare il magazzino
     * @param int $prodId ID del prodotto da aggiornare
     * @param array $data Dati da modificare (es. ['OrdRQuantita' => 5])
     * @throws \Exception Se l'ordine non è stato caricato preventivamente
     */
    public function updateRiga(ProdottoService $ProdService, int $prodId, array $data): bool
    {
        if (empty($this->datiOrdine)) throw new \Exception("Ordine non caricato.");

        // Whitelist: permettiamo solo l'aggiornamento della quantità
        $fillable = array_intersect_key($data, array_flip(['OrdRQuantita']));
        if (empty($fillable)) return false;

        try {
            $this->repo->beginTransaction();

            // 1. Logica Giacenza: calcola la differenza e aggiorna il magazzino
            if (isset($fillable['OrdRQuantita'])) {
                $this->processGiacenzaUpdate($ProdService, $prodId, (float)$fillable['OrdRQuantita']);
            }

            // 2. Persistenza: salva la modifica alla riga
            $this->repo->updateRiga($this->datiOrdine['OrdineID'], $prodId, $fillable);

            // 3. Ricalcolo: rinfresca i dati in memoria e aggiorna i totali in testata
            $this->load($this->datiOrdine['OrdineID']);
            $nuoviTotali = $this->calcolaTotaliOrdine();

            $this->repo->updateTestata($this->datiOrdine['OrdineID'], $nuoviTotali);

            $this->repo->commit();
            $this->load($this->datiOrdine['OrdineID']); // Sincronizzazione finale

            return true;
        } catch (\Exception $e) {
            if ($this->repo->inTransaction()) $this->repo->rollBack();
            error_log("Errore updateRiga: " . $e->getMessage());
            return false;
        }
    }

    /**
     * Annulla/Elimina logicamente un ordine ripristinando le giacenze.
     */
    public function delete(ProdottoService $ProdService): bool
    {
        try {
            $this->repo->beginTransaction();

            // Ripristina le quantità a magazzino prima di chiudere l'ordine
            $this->ripristinaGiacenzaOrdine($ProdService);

            // Porta l'ordine in stato "Respinto/Cancellato"
            $this->repo->updateTestata($this->datiOrdine['OrdineID'], [
                'OrdStatus' => self::STATUS_RESPINTO_CANCELLATO
            ]);

            return $this->repo->commit();
        } catch (\Exception $e) {
            if ($this->repo->inTransaction()) $this->repo->rollBack();
            return false;
        }
    }

    /**
     * Cerca una riga d'ordine specifica tra quelle già caricate in locale.
     */
    private function filterSingolaRigaLocal(string $campo, $valore): ?array
    {
        if (empty($this->righeOrdine)) {
            throw new \Exception("Ordine non caricato. Usa load() prima.");
        }
        foreach ($this->righeOrdine as $riga) {
            if (isset($riga[$campo]) && $riga[$campo] == $valore) return $riga;
        }
        return null;
    }

    /**
     * Cerca i dati anagrafici di un prodotto tra quelli caricati in locale.
     */
    private function filterProdottiOrdine(string $campo, $valore): ?array
    {
        if (empty($this->prodottiOrdine)) {
            throw new \Exception("Ordine non caricato. Usa load() prima.");
        }
        foreach ($this->prodottiOrdine as $prod) {
            if (isset($prod[$campo]) && $prod[$campo] == $valore) return $prod;
        }
        return null;
    }

    /**
     * Gestisce la movimentazione del magazzino basandosi sulla differenza di quantità.
     */
    private function processGiacenzaUpdate(ProdottoService $ProdService, int $prodId, float $qtaNuova): void
    {
        $riga = $this->filterSingolaRigaLocal('OrdProdottoID', $prodId);
        if (!$riga) return;

        // Calcola delta: positivo (incremento ordine = decremento magazzino), negativo viceversa
        $diff = $qtaNuova - (float)$riga['OrdRQuantita'];
        if ($diff === 0.0) return;

        $canOnline = $this->canEditGiacenzaOnline();
        $canMag = $this->canEditGiacenzaMag();

        if ($canOnline === true || $canMag === true) {
            $tipoOp = ($diff > 0) ? $ProdService::DECREMENTO_GIACENZA : $ProdService::INCREMENTO_GIACENZA;
            $ProdService->updateGiacenzaProdotto($prodId, abs($diff), $tipoOp, $canOnline, $canMag);
        }
    }

    /**
     * Regole di Business per la giacenza Online.
     * Distingue tra utenti VIP (Commerciali) e Privati.
     */
    private function canEditGiacenzaOnline(string $intent = "update"): bool
    {
        $isVip = $this->datiOrdine['TipoUtente'] >= self::PESO_VIP;
        $status = $this->datiOrdine['OrdStatus'];

        if ($isVip) {
            // VIP: Sempre in delete, o se non ancora spedito (status <= 3)
            return ($intent === "delete") ?: ($status <= self::STATUS_PAGATO);
        } else {
            // Privati: Solo se l'ordine è in stato Pagato
            return ($status === self::STATUS_PAGATO);
        }
    }

    /**
     * Regole di Business per la giacenza di Magazzino fisico.
     * Attivo solo quando l'ordine è in fase di confezionamento.
     */
    private function canEditGiacenzaMag(): bool
    {
        return $this->datiOrdine['OrdStatus'] === self::STATUS_CONFEZIONATO;
    }

    /**
     * Cicla tutte le righe e restituisce i prodotti al magazzino.
     */
    public function ripristinaGiacenzaOrdine(ProdottoService $ProdService)
    {
        $canOnline = $this->canEditGiacenzaOnline(intent: "delete");
        $canMag = $this->canEditGiacenzaMag();

        if ($canOnline || $canMag) {
            foreach ($this->righeOrdine as $riga) {
                $ProdService->updateGiacenzaProdotto(
                    (int)$riga['OrdProdottoID'],
                    (int)$riga['OrdRQuantita'],
                    $ProdService::INCREMENTO_GIACENZA,
                    $canOnline,
                    $canMag
                );
            }
        }
    }

    /**
     * Ricalcola i totali dell'ordine (Imponibile e Ivato) partendo dalle righe.
     * Utilizza round a 3 decimali per precisione contabile.
     */
    public function calcolaTotaliOrdine(): array
    {
        $totali = [
            'OrdTotMerce'        => 0.0, // Totale finale ivato
            'OrdImponibileMerce' => 0.0, // Somma imponibili prodotti
            'OrdImponibileSped'  => 0.0, // Imponibile della spedizione
            'OrdImpTot'          => 0.0, // Subtotale prodotti ivato
        ];

        foreach ($this->righeOrdine as $riga) {
            $prodotto = $this->filterProdottiOrdine("ProdottoID", $riga['OrdProdottoID']);

            $prezzoUnitario = (float)$prodotto['ProdPrezzo'];
            $percentualeIva = (float)$riga['OrdRPercIvaApplicata'];
            $quantita       = (float)$riga['OrdRQuantita'];

            // Calcolo riga ivata
            $totaleRigaIvato = round($prezzoUnitario * $quantita, 3);

            // Calcolo imponibile tramite CalcoliService::calcolaImponibile
            $imponibileUnitario = $this->calcolaImponibile($prezzoUnitario, $percentualeIva);
            $imponibileRiga = $imponibileUnitario * $quantita;

            $totali['OrdImpTot'] += $totaleRigaIvato;
            $totali['OrdImponibileMerce'] += $imponibileRiga;
        }

        // Calcolo Spese di Spedizione
        $costiSpedIvato = (float)($this->datiOrdine['OrdCostiSped'] ?? 0.0);
        $ivaSped        = (float)($this->datiOrdine['OrdPercIvaSped'] ?? 0.0);

        $totali['OrdImponibileSped'] = $this->calcolaImponibile($costiSpedIvato, $ivaSped);
        $totali['OrdTotMerce'] = round($totali['OrdImpTot'] + $costiSpedIvato, 3);

        // Arrotondamenti finali
        $totali['OrdImponibileMerce'] = round($totali['OrdImponibileMerce'], 3);
        $totali['OrdImponibileSped']  = round($totali['OrdImponibileSped'], 3);

        return $totali;
    }
}
