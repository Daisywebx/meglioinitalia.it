
<?php
require_once($_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\init.php');
require_once($_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\dbConn.php');

$id = $_GET["id"];

$query = "DELETE FROM cnflang WHERE ID = $id";
if (mysqli_query($conn, $query)) {
    header("location: index.php");
} else {
    echo "Something went wrong. Please try again later.";
}
