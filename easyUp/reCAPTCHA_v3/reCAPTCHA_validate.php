<?php


require_once $_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\init.php';

use App\Helpers\AldClConfigHandler as Cnf;

$config = new Cnf; // Istanza della classe Cnf per la gestione dei file di configurazione

$configFilePath = $_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\config.php';

$config->php_Alder_loadConfigFile($configFilePath);
$recaptchaPrivateKey =  $config->php_Alder_getConfigValue("recaptcha_private_key");


$token = $_POST['token'];
$action = $_POST['action'];

$curlData = array(
	'secret'	=> $recaptchaPrivateKey,
	'response'	=> $token
);

$ch = curl_init();
curl_setopt($ch, CURLOPT_URL, "https://www.google.com/recaptcha/api/siteverify");
curl_setopt($ch, CURLOPT_POST, 1);
curl_setopt($ch, CURLOPT_POSTFIELDS, http_build_query($curlData));
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
$curlResponse = curl_exec($ch);

$captchaResponse = json_decode($curlResponse, true);



if (
	$captchaResponse['success'] == '1'
	&& $captchaResponse['action'] == $action
	&& $captchaResponse['score'] >= 0.5
	&& $captchaResponse['hostname'] ==  $_SERVER['SERVER_NAME']
) {
	echo "true";
} else
	echo "false";