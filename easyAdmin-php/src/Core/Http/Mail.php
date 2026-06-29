<?php

// Classe per invio mail tramite libreria PhpMailer.

namespace App\Core\Http;

use PHPMailer\PHPMailer\PHPMailer;
use PHPMailer\PHPMailer\Exception;

use App\Core\Config\ConfigHandler;

require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/config/phpMailerConf.php';

class Mail
{
    private $mail;
    private $headerHtml = "";
    private $bodyHtml = "";
    private $footerHtml = "";

    private  $mailConf = [
        'smtp_host' => 'mailing.aldersoft.com',
        'smtp_username' => 'aldersoft05@mailing.aldersoft.com',
        'smtp_pwd' => 'WMSH11&4',
        'smtp_encryption' => PHPMailer::ENCRYPTION_SMTPS,
        'smtp_port' => 465,
        'smtp_from_email' => '',
        'smtp_from_name' => '',
    ];

    public function __construct()
    {
        $Cnf = ConfigHandler::getInstance();

        $this->mailConf['smtp_from_email'] = $Cnf->get('AdminMail');
        $this->mailConf['smtp_from_name'] = $Cnf->get('vCDSN');

        $this->mail = new PHPMailer(true);

        // Configurazione del Server
        $this->mail->isSMTP(); // Usa SMTP
        $this->mail->Host       = $this->mailConf['smtp_host']; // Indirizzo server SMTP
        $this->mail->SMTPAuth   = true; // Abilita autenticazione SMTP
        $this->mail->Username   = $this->mailConf['smtp_username']; // SMTP username
        $this->mail->Password   = $this->mailConf['smtp_pwd']; // SMTP password
        $this->mail->SMTPSecure = $this->mailConf['smtp_encryption']; // TLS o SSL
        $this->mail->Port       = $this->mailConf['smtp_port']; // Porta TCP
        $this->mail->CharSet    = 'UTF-8';

        /*         
        // All'interno del costruttore della classe, aggiungi queste righe di debug:
        $this->mail->SMTPDebug = 3;

        // Per test - poco sicuro
         $this->mail->SMTPOptions = [
            'ssl' => [
                'verify_peer' => false,
                'verify_peer_name' => false,
                'allow_self_signed' => true,
                'cafile' => 'D:\Plesk\Additional\PHPSettings\cacert.pem' // Inserisci il percorso reale qui
            ]
        ]; */


        // Mittente predefinito
        $this->mail->setFrom($this->mailConf['smtp_from_email'], $this->mailConf['smtp_from_name']);
    }

    public function buildHeader($subject = "", $title = "", $linkLogo = "")
    {
        $this->headerHtml = "
        <html>
        <head>
            <meta charset='utf-8'>
            <meta http-equiv='X-UA-Compatible' content='IE=edge'>
            <meta name='description' content=''>
            <meta name='viewport' content='width=device-width, initial-scale=1'>
            <title>' . $subject . '</title>
            <style>
                body { font-family: Arial, sans-serif; color: #333; line-height: 1.6; }
                .container { width: 100%; max-width: 600px; margin: 0 auto; border: 1px solid #eee; padding: 20px; }
                .header { background-color: #f8f9fa; padding: 10px; text-align: center; border-bottom: 2px solid #007bff; }
            </style>
        </head>
        <body>
            <div class='container'>
            <img src='" . $linkLogo . "' style='display: block; max-width:250px; border: 0; margin:20px 0 30px;'/>";

        return $this; // Ritorna l'oggetto per concatenare i metodi (Fluent Interface)
    }

    public function buildBody($content)
    {
        $this->bodyHtml = "<div class='content' style='padding: 20px 0;'>" . $content . "</div>";

        return $this;
    }

    public function buildFooter($signature = "")
    {
        $this->footerHtml = "
                <div class='footer' style='font-size: 12px; color: #777; border-top: 1px solid #eee; padding-top: 10px; margin-top: 20px;'>
                    <p>" . $signature . "</p>
                </div>
            </div>
        </body>
        </html>";

        return $this;
    }

    // --- METODO DI INVIO ---


    public function sendEmail($to = [], $subject = "", $content, $cc = [], $bcc = [], $from = null)
    {
        $Cnf = ConfigHandler::getInstance();

        try {
            // Svuota indirizzi precedenti per evitare invii duplicati se la classe viene riutilizzata
            $this->mail->clearAddresses();
            $this->mail->clearCCs();
            $this->mail->clearBCCs();

            $this->mail->clearCustomHeaders();

            // 1. Gestione dinamica del FROM
            if ($from && isset($from['email'])) {
                // Sovrascrive il mittente per questa specifica mail
                $name = $from['name'] ?? '';
                $this->mail->setFrom($from['email'], $name);
            } else {
                // Altrimenti si assicura di usare quello di default
                $name = $this->mailConf['smtp_from_name'] ?? '';
                $this->mail->setFrom($this->mailConf['smtp_from_email'], $this->mailConf['smtp_from_name']);
            }

            // Destinatario principale
            $toList = is_array($to) ? $to : [$to];

            foreach ($toList as $email) {
                $this->mail->addAddress(trim($email));
            }

            // Aggiunta CC (Copia Conoscenza)
            if (!empty($cc)) {
                $ccList = is_array($cc) ? $cc : [$cc];
                foreach ($ccList as $email) {
                    $this->mail->addCC(trim($email));
                }
            }

            // Aggiunta BCC (Copia Conoscenza Nascosta)
            if (!empty($bcc)) {
                $bccList = is_array($bcc) ? $bcc : [$bcc];
                foreach ($bccList as $email) {
                    $this->mail->addBCC(trim($email));
                }
            }

            $domain = $Cnf->get('vCDSN');
            $protocol = ($Cnf->get('ModHttpsAttivo') == 'True') ? 'https://www.' : 'http://www.';

            $srcLogo = $protocol . $domain . '/Pagine/Sfondi/' . $Cnf->get('HeaderLogoMail');;


            $this->buildHeader($subject, $subject, $srcLogo);
            $this->buildBody($content);
            $this->buildFooter($domain);

            // Unione delle parti del messaggio
            $fullMessage = $this->headerHtml . $this->bodyHtml . $this->footerHtml;

            // Contenuto
            $this->mail->isHTML(true);
            $this->mail->Subject = $subject;
            $this->mail->Body    = $fullMessage;
            $this->mail->AltBody = strip_tags(str_replace('<br>', "\n", $this->bodyHtml)); // Versione testo semplice

            $this->mail->send();
            return true;
        } catch (Exception $e) {
            return "Errore nell'invio: {$this->mail->ErrorInfo}";
        }
    }
}
