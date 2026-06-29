<?php
require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/bootstrap.php';

use App\Core\Http\FileUploader;
use App\View\Components\FlashMessage;

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (isset($_FILES['registro_excel'])) {

        $uploadDir = $_SERVER['DOCUMENT_ROOT'] . "/easyUp/output-google-search-console/";

        $uploader = new FileUploader($uploadDir);

        // Puliamo la cartella prima di procedere con il nuovo caricamento
        $uploadedName = $uploader->clearDirectory()
            ->setAllowedExtensions(['xlsx'])
            ->setMaxSize(10)
            ->upload($_FILES['registro_excel']);

        if ($uploadedName) {
            FlashMessage::addFlashMessage("success", "File <strong>" . $uploadedName . " </strong> caricato correttamente");
        } else {
            $errors = $uploader->getErrors();
            foreach ($errors as $error) {
                FlashMessage::addFlashMessage("danger", $error);
            }
        }
    }
}

header("location: /easyAdmin-php/admin/analisi-gsc");