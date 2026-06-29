<?php

/* 
Ultima modifica: 19-02-2025 Davide
*/

require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/bootstrap.php';

use App\Core\Db\DatabaseManager;

$Db = DatabaseManager::getInstance();

$term = $_POST['term'] ?? '';

$query = '';
$filter = '';
$res = null;

if ($term != '') {

    $join = 'LEFT JOIN catschede ON cp.SchedaID = catschede.SchedaID LEFT JOIN listiva ON cp.ProdIvaID = listiva.ID';
    $orderBy = 'ORDER BY cp.ProdCod DESC';
    $query = 'SELECT cp.ProdottoID, cp.ProdCod, cp.ProdNome' . $langArea . ', cp.ProdCodEAN, catschede.SchTxt1, cp.ProdPrezzo as Prezzo FROM catprodotti AS cp';

    $filter .= 'WHERE cp.ProdCod LIKE "%' . $term . '%" OR cp.ProdNome' . $langArea . ' LIKE "%' . $term . '%"';

    $query = $query . ' ' . $join . ' ' . $filter . ' ' . $orderBy;

    $res = $Db->get($query);
}

$res = json_encode($res);

echo $res;
