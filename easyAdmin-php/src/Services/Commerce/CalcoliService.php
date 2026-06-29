<?php

namespace App\Services\Commerce;

class CalcoliService
{
    public function __construct() {}

    function calcolaImponibile($totale, $aliquota = 0): float
    {
        $imponibile = ($totale / (100 + $aliquota)) * 100;

        return round($imponibile, 4);
    }

    function calcolaIVA($imponibile, $aliquota = 0): float
    {
        $imposta = ($imponibile * $aliquota) / 100;

        return round($imposta, 4);
    }

    function scorporaIVA($totale, $aliquota = 0): float
    {
        $imponibile = $this->calcolaImponibile($totale, $aliquota);
        $scorporo = $totale - $imponibile;

        return round($scorporo, 4);
    }

    function calcolaPrezzoScontato($totale, $sconto = 0, $scontoA = 0, $scontoB = 0, $scontoC = 0, $prodNonScontabile = '0'): float
    {
        $totaleScontato = $totale;

        if ($prodNonScontabile === '0') {
            $scontoTot = $sconto + $scontoA + $scontoB + $scontoC;
            $totaleScontato = $totale - $totale * $scontoTot / 100;
        } else {
            $totaleScontato = $totale - $totale * $sconto / 100;
        }

        return round($totaleScontato, 4);
    }

    function calcolaPrezzoIvato($imponibile, $aliquota): float
    {
        $imposta = ($imponibile * $aliquota) / 100;
        $totaleIvato = $imponibile + $imposta;

        return round($totaleIvato, 4);
    }

    function calcolaSconto($prezzoListino, $prezzoVendita): int
    {
        //ATTENZIONE VA MESSO UN CONTROLLO SUI VALORI A ZERO
        if ($prezzoListino > 0 && $prezzoVendita > 0) {
            //$percSconto = (($prezzoListino - $prezzoVendita) / $prezzoListino) * 100;
            $percSconto = 100 - ($prezzoVendita * 100) / $prezzoListino;
            $percSconto = round($percSconto, 0);
        } else {
            $percSconto = 0;
        }
        return (int) $percSconto;
    }

    /**
     * Calcola la percentuale di sconto da applicare in base al tipo di utente e se il prodotto è scontabile o meno.
     *
     * @param string $prodNonScontabile Indica se il prodotto non è scontabile ('0' = scontabile, '1' = non scontabile).
     * @param float $prodSconto Percentuale di sconto del prodotto (ProdSconto in tabella).
     * @param float $percScontoTipoUtente Percentuale di sconto aggiuntiva per il tipo di utente. (Da prendere previa query)
     * @return float La percentuale totale di sconto da applicare.
     */
    function calcolaPercSconto($prodNonScontabile, $prodSconto, $percScontoTipoUtente = 0, $scontoIntestatario = null): float
    {

        /* 
    // PORZIONE PER CALCOLO SCONTO TIPO UTENTE DA PASSARE A QUESTA FUNZIONE
    $scontoTipoUtente = 0;

    $querySconto = 'SELECT ScontoUtente FROM listtipoutente WHERE TipoUtenteID = ' . $cookieUtenteTipo;
    $res = $Db->php_Alder_getDbData($querySconto);

    if (isset($res)) {
        $scontoTipoUtente = $res[0]['ScontoUtente'] ?? 0;
        $scontoTipoUtente = intval($scontoTipoUtente);
    }

    */
        if ($scontoIntestatario != null)
            return $scontoIntestatario;

        $percSconto = $prodSconto;

        if ($prodNonScontabile == '0') {
            $percSconto += $percScontoTipoUtente;
        }

        return $percSconto;
    }


    function calcolaPrezzoScontatoNew($prezzoListino, $sconto): float
    {
        $prezzoApplicato = $prezzoListino - ($prezzoListino * $sconto / 100);

        return $prezzoApplicato;
    }
}
