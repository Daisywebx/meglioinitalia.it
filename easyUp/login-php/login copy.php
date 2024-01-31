<?php

require_once $_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\init.php';

use App\AutoLoader;

$autoloader = new AutoLoader;
$autoloader->ClassLoader("Utility", "AldClDb");

$Db = new AldClDb($conn);

$username = $_POST["username"];
$password = $_POST["password"];

$from = "Location: " . $_SERVER['HTTP_REFERER'];
$dataArr = [];

$MaxArticoli;

$query = "SELECT Password FROM anagrafica WHERE BINARY(Login) = ?";

$data = $Db->php_Alder_getDbData_Protected($query, [$username])[0];

if (isset($data)) {
    $hashedPwd = $data["Password"];
    // Verifico che la password inserita e quella nel db corrispondano
    if (password_verify($password, $hashedPwd) === false)
        header($from . '?error=pwdusernotvalid');
    else header('Location: success.html');
} else {
    header($from . '?error=nouser');
}

$Db->php_Alder_closeConnection();

exit();
