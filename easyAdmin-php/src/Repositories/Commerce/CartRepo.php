<?php

namespace App\Repositories\Commerce;

use App\Entities\Commerce\CartEntity;
use App\Core\Db\DbPdo;

class CartRepo
{

    public function __construct(protected DbPdo $Db) {}

    /* ------------------------------------- Operazioni CRUD ------------------------------------- */

    public function addItem(CartEntity $item): bool
    {
        $query = 'INSERT INTO comcarrello(CarrelloID, AnagraficaID, AgenteID, CartData, CartSessionID, CartDbOrigine, CartProdottoID, CartBundleID, CartProdottoIco, CartQuantita, CartPezzi, CartUm, CartPeso, CartPrezzoListino, CartListinoApplicato, CartNonScontabile, CartNonQuotato, CartRate, CartPrezzoNote, CartPrezzo, CartImportoRiga, CartValuta, CartImponibile, CartPercIvaApplicata, CartCodiceRiga, CartDescrRiga1, CartDescrRiga2, CartNoteRiga, CartDisponibilita, CartTipoTrasporto, CartFatturaInvia, CartCodiceID, CartScontoPromo, CartOmaggioDescr, CartDevice, CartIPAddress) VALUES ';

        $query .= '(' . $item->CarrelloID . ',' . $item->AnagraficaID . ',' . $item->AgenteID . ',"' . $item->CartData . '","' . $item->CartSessionID . '","' . $item->CartDbOrigine . '",' . $item->CartProdottoID . ',' . $item->CartBundleID . ',"' . $item->CartProdottoIco . '",' . $item->CartQuantita . ',' . $item->CartPezzi . ',"' . $item->CartUm . '",' . $item->CartPeso . ',' . $item->CartPrezzoListino . ',' . $item->CartListinoApplicato . ',' . $item->CartNonScontabile . ',' . $item->CartNonQuotato . ',' . $item->CartRate . ',"' . $item->CartPrezzoNote . '",' . $item->CartPrezzo . ',' . $item->CartImportoRiga . ',"' . $item->CartValuta . '",' . $item->CartImponibile . ',' . $item->CartPercIvaApplicata . ' ,"' . $item->CartCodiceRiga . '","' . $item->CartDescrRiga1 . '","' . $item->CartDescrRiga2 . '","' . $item->CartNoteRiga . '","' . $item->CartDisponibilita . '","' . $item->CartTipoTrasporto . '","' . $item->CartFatturaInvia . '","' . $item->CartCodiceID . '","' . $item->CartScontoPromo . '","' . $item->CartOmaggioDescr . '","' . $item->CartDevice . '","' . $_SERVER['REMOTE_ADDR'] . '")';

        return $this->Db->execute($query);
    }

    public function getCart(?int $agenteID, ?int $anagraficaID): array|null
    {
        $query = 'SELECT CarrelloID, AnagraficaID, AgenteID, CartData, CartSessionID, CartDbOrigine, CartProdottoID, CartBundleID, CartProdottoIco, CartQuantita, CartPezzi, CartUm, CartPeso, CartPrezzoListino, CartListinoApplicato, CartNonScontabile, CartNonQuotato, CartRate, CartPrezzoNote, CartPrezzo, CartImportoRiga, CartValuta, CartImponibile, CartPercIvaApplicata, CartCodiceRiga, CartDescrRiga1, CartDescrRiga2, CartNoteRiga, CartDisponibilita, CartTipoTrasporto, CartFatturaInvia, CartCodiceID, CartScontoPromo, CartOmaggioDescr, CartDevice, CartIPAddress FROM comcarrello';

        $filtro = '';

        if (isset($AgenteID)) {
            $filtro = ' WHERE AgenteID = ' . $agenteID;
        }

        if (isset($AgenteID)) {
            $filtro = ' WHERE AnagraficaID = ' . $anagraficaID;
        }

        $query .= $filtro;

        return $this->Db->get($query);
    }

    public function getCartItem(int $cartRigaID): array|null
    {
        $query = 'SELECT CarrelloID, AnagraficaID, AgenteID, CartData, CartSessionID, CartDbOrigine, CartProdottoID, CartBundleID, CartProdottoIco, CartQuantita, CartPezzi, CartUm, CartPeso, CartPrezzoListino, CartListinoApplicato, CartNonScontabile, CartNonQuotato, CartRate, CartPrezzoNote, CartPrezzo, CartImportoRiga, CartValuta, CartImponibile, CartPercIvaApplicata, CartCodiceRiga, CartDescrRiga1, CartDescrRiga2, CartNoteRiga, CartDisponibilita, CartTipoTrasporto, CartFatturaInvia, CartCodiceID, CartScontoPromo, CartOmaggioDescr, CartDevice, CartIPAddress FROM comcarrello';

        $filtro = ' WHERE CarrelloID = ' . $cartRigaID;

        $query .= $filtro;

        return $this->Db->get($query);
    }

    /**
     * @param string $fieldUpdName Nome del campo da aggiornare
     * @param string $fieldUpdValue Valore del campo da aggiornare 
     */
    public function updateCartItem(string $fieldUpdName, string $fieldUpdValue, ?int $agenteID, ?int $anagraficaID, ?int $cartRigaID): bool
    {
        $query = 'UPDATE comcarrello SET ' . $fieldUpdName . ' = ' . $fieldUpdValue;

        $filtro = '';

        if (isset($AgenteID)) {
            $filtro = ' WHERE AgenteID = ' . $agenteID;
        }
        if (isset($AgenteID)) {
            $filtro = ' WHERE AnagraficaID = ' . $anagraficaID;
        }
        if (isset($cartRigaID)) {
            $filtro = ' WHERE CarrelloID = ' . $agenteID;
        }

        $query .= $filtro;

        return $this->Db->execute($query);
    }

    public function deleteItem(?int $agenteID, ?int $anagraficaID, ?int $cartRigaID): bool
    {
        $query = 'DELETE FROM comcarrello';

        $filtro = '';

        if (isset($AgenteID)) {
            $filtro = ' WHERE AgenteID = ' . $agenteID;
        }
        if (isset($AgenteID)) {
            $filtro = ' WHERE AnagraficaID = ' . $anagraficaID;
        }
        if (isset($cartRigaID)) {
            $filtro = ' WHERE CarrelloID = ' . $agenteID;
        }

        $query .= $filtro;

        return $this->Db->execute($query);
    }
}
