
<?php
require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/bootstrap.php';
require_once PATH_SYS_FILE . "dashboard/dashboard_init.php";

use App\Core\Db\DatabaseManager;

$Db = DatabaseManager::getInstance();

$id = $_GET["id"];

$query = "DELETE FROM cnflang WHERE ID = $id";

if ($Db->execute($query) != false) {
    $Db->closeDbPdo();
    header("location: index.php");
} else {
    echo "Something went wrong. Please try again later.";
    $Db->closeDbPdo();
}

