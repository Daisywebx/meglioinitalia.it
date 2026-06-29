<?php

//$cnfsito = require('config.php'); // //configuraz manuale
require_once $_SERVER['DOCUMENT_ROOT'] . "/easyAdmin-php/init.php";

$token = $_POST['token'];
$action = $_POST['action'];
if ($modHttps =='True') {
	$cookieSecure = true;
} else
	$cookieSecure = false;

$curlData = array(
	'secret'	=> $cnfSito['recaptcha_private_key'],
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
	$cookieValue = $captchaResponse['hostname'] ."|". $captchaResponse['score'];
	//setcookie("captcha",$cookieValue, 0, "/");
	setcookie("captcha", $cookieValue, [
		'expires' => time() + 5,			//86400 1 giorno
		'path' => '/',
		'domain' => $CDSN,
		'secure' => $cookieSecure,
		'httponly' => false,
		'samesite' => 'Strict',
	]);
	echo "true";
} else
	echo "false";
