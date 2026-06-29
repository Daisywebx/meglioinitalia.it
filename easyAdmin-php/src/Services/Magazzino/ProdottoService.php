<?php

namespace App\Services\Magazzino;

use App\Repositories\Magazzino\ProdottoRepo;

/**
 * Classe ProdottoService
 * * Gestisce la logica di business relativa ai prodotti del magazzino, 
 * fungendo da intermediario tra il controller e il repository dei dati.
 */
class ProdottoService
{
    /** @var int Costante per identificare un'operazione di incremento giacenza */
    public const INCREMENTO_GIACENZA = 1;

    /** @var int Costante per identificare un'operazione di decremento giacenza */
    public const DECREMENTO_GIACENZA = 2;

    /**
     * @param ProdottoRepo $repository Istanza del repository per l'accesso ai dati
     */
    public function __construct(protected ProdottoRepo $repository) {}

    /**
     * Recupera i dati di un singolo prodotto tramite il suo ID.
     * * @param int $prodId Identificativo univoco del prodotto
     * @return array Dati del prodotto o array vuoto se non trovato
     */
    public function getProdotto(int $prodId): array
    {
        return $this->repository->findById($prodId);
    }

    /**
     * Gestisce l'aggiornamento delle giacenze (online e/o fisica) di un prodotto.
     * * Valida i dati in ingresso, determina il segno dell'operazione (+/-) 
     * e delega l'aggiornamento al repository.
     * * @param int $prodId ID del prodotto
     * @param int $qta Quantità da variare (default 0)
     * @param int $tipoOperazione Tipo di movimento (1 = Incremento, 2 = Decremento)
     * @param bool $canEditOnline Indica se aggiornare la giacenza per la vendita online
     * @param bool $canEditMag Indica se aggiornare la giacenza fisica di magazzino
     * @return bool True se l'aggiornamento è andato a buon fine, false altrimenti
     */
    public function updateGiacenzaProdotto(
        int $prodId,
        int $qta = 0,
        int $tipoOperazione = self::INCREMENTO_GIACENZA,
        bool $canEditOnline = true,
        bool $canEditMag = false
    ): bool {
        // Validazione: non procedere se la quantità è zero o se non ci sono campi da modificare
        if ($qta === 0 || (!$canEditOnline && !$canEditMag)) {
            return false;
        }

        // Determina l'operatore matematico in base al tipo di operazione richiesta
        $segno = ($tipoOperazione == self::INCREMENTO_GIACENZA) ? '+' : '-';

        // Esegue l'aggiornamento tramite il repository
        $rowsAffected = $this->repository->updateGiacenza(
            $prodId,
            $qta,
            $segno,
            $canEditOnline,
            $canEditMag
        );

        // Ritorna true se almeno una riga nel database è stata effettivamente aggiornata
        return $rowsAffected > 0;
    }

    /**
     * Recupera l'elenco degli ordini che contengono un determinato prodotto a partire da una certa data.
     * * @param int $prodottoId ID del prodotto da cercare
     * @param string $dataDa Data di inizio ricerca (formato Y-m-d)
     * @return array Lista degli ordini trovati
     */
    public function getProdottiInOrdine(int $prodottoId, string $dataDa): array
    {
        return $this->repository->getOrdiniByProdotto($prodottoId, $dataDa);
    }
}
