<?php

namespace App\Core\Http;

use Exception;

class FileUploader
{
    private array $allowedTypes = [
        'jpg'  => 'image/jpeg',
        'jpeg' => 'image/jpeg',
        'png'  => 'image/png',
        'pdf'  => 'application/pdf',
        'docx' => 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        'xlsx' => 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        'xls'  => 'application/vnd.ms-excel', // Per i vecchi file Excel se ti servono
    ];

    private int $maxSize = 5242880; // 5MB in bytes
    private string $uploadDir;
    private array $errors = [];

    public function __construct(string $uploadDir = '/easyUp/')
    {
        $this->uploadDir = rtrim($uploadDir, '/') . '/';

        if (!is_dir($this->uploadDir)) {
            if (!mkdir($this->uploadDir, 0755, true)) {
                throw new Exception("Impossibile creare la cartella di destinazione: {$this->uploadDir}");
            }
        }
    }

    /**
     * Configura le estensioni ammesse (es: ['jpg', 'png'])
     */
    public function setAllowedExtensions(array $extensions): self
    {
        // Filtriamo la mappa interna per mantenere solo quelle richieste
        $this->allowedTypes = array_intersect_key($this->allowedTypes, array_flip($extensions));
        return $this;
    }

    public function setMaxSize(int $megabytes): self
    {
        $this->maxSize = $megabytes * 1024 * 1024;
        return $this;
    }

    /**
     * Esegue l'upload
     * @param array $fileInput L'elemento di $_FILES (es: $_FILES['documento'])
     * @return string|null Il nome del file salvato o null in caso di errore
     */
    public function upload(array $fileInput): ?string
    {
        $this->errors = [];

        // 1. Errori nativi PHP
        if ($fileInput['error'] !== UPLOAD_ERR_OK) {
            $this->errors[] = "Errore di caricamento (Codice: {$fileInput['error']})";
            return null;
        }

        // 2. Controllo dimensione
        if ($fileInput['size'] > $this->maxSize) {
            $this->errors[] = "File troppo grande. Limite: " . ($this->maxSize / 1024 / 1024) . "MB";
        }

        // 3. Controllo Estensione e MIME Type (Sicurezza avanzata)
        $extension = strtolower(pathinfo($fileInput['name'], PATHINFO_EXTENSION));
        $finfo = finfo_open(FILEINFO_MIME_TYPE);
        $mimeType = finfo_file($finfo, $fileInput['tmp_name']);
        finfo_close($finfo);

        if (!isset($this->allowedTypes[$extension]) || $this->allowedTypes[$extension] !== $mimeType) {
            $this->errors[] = "Tipo di file non consentito o non valido.";
        }

        if (!empty($this->errors)) return null;

        // 4. Generazione nome univoco
        //$fileName = bin2hex(random_bytes(16)) . "." . $extension;

        $fileName = pathinfo($fileInput['name'], PATHINFO_FILENAME) . "." . $extension; // Utilizzo il nome proprio del file 
        $targetFile = $this->uploadDir . $fileName;

        // 5. Spostamento file
        if (move_uploaded_file($fileInput['tmp_name'], $targetFile)) {
            return $fileName;
        }

        $this->errors[] = "Errore nel salvataggio del file sul server.";
        return null;
    }

    /**
     * Elimina tutti i file presenti nella cartella di upload configurata.
     * Utile quando si vuole mantenere un solo file alla volta.
     */
    public function clearDirectory(): self
    {
        // Scansiona la cartella escludendo i puntatori di sistema . e ..
        $files = array_diff(scandir($this->uploadDir), array('.', '..'));

        foreach ($files as $file) {
            $filePath = $this->uploadDir . $file;
            if (is_file($filePath)) {
                unlink($filePath); // Elimina il file
            }
        }

        return $this; // Ritorna l'istanza per permettere il concatenamento (fluent interface)
    }

    public function getErrors(): array
    {
        return $this->errors;
    }
}
