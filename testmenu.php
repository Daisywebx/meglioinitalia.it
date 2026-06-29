<?php
require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/init.php';

//***** */ CONFIGURAZIONI PAGINA
$mostraHeader = false;

/* ---------------- DB ---------------- */
require_once $pathSysfile . 'dbConn.php';
$autoloader->ClassLoader("Utility", "AldClDb");
$Db = new AldClDb($conn);


$menuPosiz = 2;

$SQLfiltra = " WHERE MenuVisibile = '1' AND MenuPos=$menuPosiz";
$SQLcampi = "MenuLang$langArea, URLRewrite$langArea";

if ($cookieActiveLang !== $langPred)
    $SQLcampi = $SQLcampi . ", " . "MenuLang$langAreaPred, URLRewrite$langAreaPred";

// Menu - Sezioni principali (VARIABILIZZARE PER LINGUA)
$SQL = "SELECT MenuPos, $SQLcampi, MenuLink, MenuTarget, MenuStileClass, MenuParent, MenuParent2, MenuID, MenuInc, MenuParam1, MenuParam2, MenuParam3 FROM menu $SQLfiltra ORDER BY MenuPos, MenuList";
$menuHeaderArr = $Db->php_Alder_getDbData($SQL);

$autoloader->ClassLoader('Template', 'Menu');
$autoloader->ClassLoader('Utility', 'AldClDb');


$Menu = new Menu($Db, $menuHeaderArr, $langArea, $langAreaPred);

require_once $pathPubTemplate . 'layout/PageTplStart.php';
?>
    <!-- INIZIO CONTENUTO -->
    <div class="container">
        ....
    </div>
    <!-- FINE CONTENUTO -->
  <?php
    require_once $pathPubTemplate . 'layout/PageTplEnd1.php';
  ?>
  <!-- Other JavaScript Libraries -->
  <?php
    require_once $pathPubTemplate . 'layout/PageTplEnd2.php';
  ?>
  