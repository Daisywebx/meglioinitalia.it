<?php

/*

File related operations handler

Modifiche: aggiunti return type e argument type declarations, migliorati i commenti dei metodi

Ultima modifica: 24/10/2024
Effettuata da: Davide

*/

namespace App\Core\Http;

use App\Core\Testing\Logger;
use Exception;

class FileHandler
{

    protected $arrFilesPathsRiepilogo = array();
    protected $arrFilesNameRiepilogo = array();

    public function fileExists(string $filePath = ""): bool
    {
        if (!is_readable($_SERVER['DOCUMENT_ROOT'] . $filePath)) {
            //$Logger->error("Errore: File mancante o non leggibile: " . $filePath);
            return false;
        }

        return true;
    }
    

    // Metodo formFileUpload DA RIVEDERE: GESTIONE EXCEPTION, VALORE RETURN
    /**
     * Funzione per gestire l'upload di file inviati tramite form, o comunque di file appartenenti all'entità $_FILES
     * 
     * @param array $arrFile L'intero oggetto $_FILES
     * @param int|string $id ID utente
     * @param array $arrNomiFiles Array dei nomi da assegnare ai file
     */
    public function formFileUpload(array $arrFiles, string $id, array $arrNomiFiles): mixed
    {
        // Valori di configurazione generale
        global $CDSN;
        global $modHttps;

        $domain = $CDSN;
        $protocol = ($modHttps == 'True') ? 'https://www.' : 'http://www.';

        $storeFolder = $_SERVER['DOCUMENT_ROOT'] . '\easyUp\users\\'; // Prendere da config
        $storeFolderMail = $protocol . $domain . '/Pagine/Sfondi/';

        $arrFilesName = array(); // (Per mail) - Array nome files per il riepilogo
        $arrFilesPath = array(); // (Per mail) - Array percorsi file su sever da usare come link per scaricarli

        if (!empty($arrFiles)) {

            for ($i = 0; $i < count($arrFiles['file']['name']); $i++) {

                $tempFile = $arrFiles['file']['tmp_name'][$i]; // Nome temporaneo del file utilizzato per l'upload
                $filename = "";

                if (sizeof($arrNomiFiles) > 0)
                    $filename = $arrNomiFiles[$i];
                else
                    $filename = $id . "_" . php_mlg_CurrentDate() . "_" . $arrFiles['file']['name'][$i]; // Costruzione nome file (es. test_32_kras.jpg)

                $targetFile =  $storeFolder . $filename;
                $targetFileMail = $storeFolderMail . $filename;

                // File extension check
                // To-do : check the file headers to provide a stronger control
                if ($this->checkFormat($filename) == true) {

                    $filename = $this->cleanFileName($filename); // Ripulisco il nome del file

                    if ($arrFiles['file']['error'][$i] === UPLOAD_ERR_OK) {
                        if (move_uploaded_file($tempFile, $targetFile)) {
                            array_push($arrFilesPath, $targetFileMail);
                            array_push($arrFilesName, $filename);
                        }
                    } else {
                        throw new Exception($arrFiles['file']['error'][$i]);
                    }
                } else {
                    echo "Formato file non accettato: " . $arrFiles['file']['name'][$i];
                }
            }
            if (count($arrFilesPath) > 0 && count($arrFilesName) > 0)
                $this->setArrRiepilogoFile($arrFilesPath, $arrFilesName);
            else
                return false;
        } else {
            return false;
        }
    }


    /**
     * Funzione per gestire l'upload di file senza entità $_FILES. creandone di nuovi o aggiornando il contenuto di quelli esistenti in remoto
     * 
     * @param string $destinationUrl URL di destinazione del file compreso del nome del file stesso ( es. $_SERVER['DOCUMENT_ROOT'] . '\Pagine\file.txt' )
     * @param string $content Contenuto del file
     * @param bool $configFile Discriminante per capire se il file è di configurazione o meno. Se è un file di configurazione, controllo per delle estensioni specifiche
     * 
     * @return bool
     */
    protected function createFile(string $destinationUrl, string $content, bool $configFile = false): bool
    {
        // 1. Assicurati che il percorso sia assoluto rispetto al server
        // Se $destinationUrl inizia con /, lo concateniamo alla document_root
        $basePath = rtrim($_SERVER['DOCUMENT_ROOT'], DIRECTORY_SEPARATOR);
        $absolutePath = $basePath . DIRECTORY_SEPARATOR . ltrim($destinationUrl, DIRECTORY_SEPARATOR);

        // 2. Estrai il nome del file dall'ultimo segmento
        $nomeFile = $this->cleanFileName(basename($absolutePath));

        // 3. La directory di destinazione è il genitore del percorso assoluto
        $directoryDest = dirname($absolutePath);

        error_log("DOCUMENT ROOT: " . $_SERVER['DOCUMENT_ROOT']);
        error_log("TENTATIVO DI CREAZIONE IN: " . $directoryDest);

        if ($this->checkFormat($nomeFile, $configFile) == false) {
            return false;
        }

        // 4. Crea la directory se non esiste
        if (!is_dir($directoryDest)) {
            // Su Windows 0777 viene ignorato, ma 'true' permette la creazione ricorsiva
            if (!mkdir($directoryDest, 0777, true)) {
                throw new Exception("Error creating the directory: " . $directoryDest);
            }
        }

        $finalPath = $directoryDest . DIRECTORY_SEPARATOR . $nomeFile;

        if (!file_exists($finalPath)) {
            // Creo un file editabile con il flagx x+
            if (!fopen($finalPath, "x+")) {
                throw new Exception("Errore nella creazione del file al percorso $finalPath <br>");
                return false;
            } else {
                if (!file_put_contents($finalPath, $content)) {
                    throw new Exception("Errore nel popolamento del file appena creato <br>");
                    return false;
                }
            }
        } else {
            if ($configFile == false) {
                if (!file_put_contents($finalPath, $content)) {
                    throw new Exception("Errore nel popolamento del file esistente <br>");
                    return false;
                }
            }
        }

        return true;
    }


    /**
     * Funzione per gestire l'eliminazione di un file dato un percorso
     * 
     * @param string $destinationUrl URL del file compreso del nome del file stesso ( es. $_SERVER['DOCUMENT_ROOT'] . '\Pagine\file.txt' )
     * 
     * @return bool
     */
    protected function deleteFile(string $destinationUrl): bool
    {
        if (!file_exists($destinationUrl))
            return false;
        else {
            if (!unlink($destinationUrl))
                return false;
        }

        return true;
    }


    /* -------------- Funzioni ausiliarie per i file -------------- */

    /**
     * Imposto le stringhe di riepilogo file, una per i percorsi, una per i nomi
     */
    protected function setArrRiepilogoFile($arrPercorsiFile, $arrNomiFiles): void
    {
        $this->arrFilesPathsRiepilogo = $arrPercorsiFile;
        $this->arrFilesNameRiepilogo = $arrNomiFiles;
    }


    /**
     * Ritorno l'array dei percorsi dei file 
     */
    protected function getArrFilesPath(): array
    {
        return $this->arrFilesPathsRiepilogo;
    }


    /**
     * Ritorno l'array dei nomi dei file 
     */
    protected function getArrFiles(): array
    {
        return $this->arrFilesNameRiepilogo;
    }


    /**
     * Ritorno la lista coi link dei file caricati 
     */
    protected function getRiepilogoFile(): string
    {
        $string = '<h5>FILE CARICATI</h5>';

        foreach ($this->arrFilesPathsRiepilogo as $key => $f) {
            $string .= "<p><a href='$f'>" . $this->arrFilesNameRiepilogo[$key] . "</a></p>";
        };

        return $string;
    }


    /**
     * Ripulisco il nome del file
     * 
     * @param string $filename
     */
    protected function cleanFileName($filename): string
    {
        $filename = mb_ereg_replace("([^\w\s\d\-_~,;\[\]\(\).])", '', $filename);
        // Remove any runs of periods
        $filename = mb_ereg_replace("([\.]{2,})", '', $filename);
        $filename = trim(htmlspecialchars($filename, ENT_QUOTES | ENT_HTML5));

        return $filename;
    }

    protected function fixNomeFile($string)
    {
        // Silvia
        // ex cleanText
        $cleanedString = trim(htmlspecialchars($string, ENT_QUOTES | ENT_HTML5));
        $cleanedString = str_replace(' ', '_', $cleanedString);        // Replaces all spaces with underscore
        //$cleanedString = $this->fixAccentedCharacters($cleanedString);
        //$cleanedString = $this->cleanTextSpechars($cleanedString);

        return $cleanedString;
    }

    /**
     * Controllo il formato del file
     * 
     * @param string $filename 
     * @param bool|false $configFile Valore bool per distinguere il controllo dell'estensione
     */
    private function checkFormat(string $filename, bool $configFile = false): bool
    {
        $regex = "/\.(7z|txt|bmp|csv|doc|docx|gz|gzip|jpeg|jpg|webp|ods|odt|pdf|png|qt|ram|rar|rtf|tar|tgz|xls|xlsx|xml|zip)$/";

        // Se $configfile == true controllo le estensioni accettate per file di configurazione
        if ($configFile == true)
            $regex = "/\.(txt|csv|xls|xlsx|xml|php|asp)$/";


        if (preg_match($regex, $filename) == false)

            return false;
        else return true;
    }
}
