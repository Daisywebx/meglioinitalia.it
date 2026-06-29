<?php

namespace App\Core\Http;

use Exception;

class CurlRequest
{

    /**
     * @param string $url Url per la richiesta GET
     * @param array $headers Array degli header (possono contenere chiavi di autenticazione, token ecc.) 
     */
    public function curlGet($url, $headers = [])
    {
        $ch = curl_init($url);
        curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);

        if (!empty($headers)) {
            curl_setopt($ch, CURLOPT_HTTPHEADER, $headers);
        }

        $response = curl_exec($ch);

        if (curl_errno($ch)) {
            $error = curl_error($ch);
            curl_close($ch);
            throw new Exception("cURL Error: $error");
        }

        curl_close($ch);
        return $response;
    }

    public function curlPost($url, $data = [], $headers = [])
    {
        $ch = curl_init($url);
        curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
        curl_setopt($ch, CURLOPT_POST, true);

        // Imposta Content-Type: application/json se non già presente
        $hasJsonHeader = false;
        foreach ($headers as $header) {
            if (stripos($header, 'Content-Type:') === 0) {
                $hasJsonHeader = true;
                break;
            }
        }
        if (!$hasJsonHeader) {
            $headers[] = 'Content-Type: application/json';
        }
        if (!empty($headers)) {
            curl_setopt($ch, CURLOPT_HTTPHEADER, $headers);
        }

        // Codifica i dati in JSON
        if (!empty($data)) {
            curl_setopt($ch, CURLOPT_POSTFIELDS, is_string($data) ? $data : json_encode($data));
        }

        $response = curl_exec($ch);

        if (curl_errno($ch)) {
            $error = curl_error($ch);
            curl_close($ch);
            throw new Exception("cURL Error: $error");
        }

        curl_close($ch);
        return $response;
    }
}

// ESEMPIO GET
// require_once 'CurlRequest.php';

// $curl = new CurlRequest();

// try {
//     $response = $curl->curlGet('https://jsonplaceholder.typicode.com/posts/1');
//     $data = json_decode($response, true);
//     print_r($data);
// } catch (Exception $e) {
//     echo 'Errore: ' . $e->getMessage();
// }


// ESEMPIO post
// require_once 'CurlRequest.php';

// $curl = new CurlRequest();

// $url = 'https://api.esempio.com/login';
// $token = 'QpwL5tke4Pnpja7X4'; // ricevuto dal login
// $data = [
//     'username' => 'pippo',
//     'password' => 'pluto123'
// ];
// $headers = [
//     "Authorization: Bearer $token"
// ];

// try {
//     $response = $curl->curlPost($url, $data, $headers);
//     $result = json_decode($response, true);
//     print_r($result);
// } catch (Exception $e) {
//     echo 'Errore: ' . $e->getMessage();
// }


// // ESEMPIO richiesta token
// require_once 'CurlRequest.php';

// $curl = new CurlRequest();

// try {
//     $url = 'https://reqres.in/api/login';
//     $data = [
//         'email' => 'eve.holt@reqres.in',
//         'password' => 'cityslicka'
//     ];

//     $response = $curl->curlPost($url, $data);
//     $result = json_decode($response, true);

//     $token = $result['token']; // ad esempio: "QpwL5tke4Pnpja7X4"

//     echo "Token ricevuto: $token\n";
// } catch (Exception $e) {
//     echo 'Errore: ' . $e->getMessage();
// }
