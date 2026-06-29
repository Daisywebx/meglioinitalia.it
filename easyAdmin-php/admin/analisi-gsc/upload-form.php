<?php
require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/bootstrap.php';
require_once PATH_SYS_FILE . "dashboard/dashboard_init.php";

$breadCrumbs->add("Dashboard Admin", "/easyAdmin-php/admin/dashboard.php");
$breadCrumbs->add("Gestione GSC", "/easyAdmin-php/admin/analisi-gsc/upload-form.php");

require_once $pathTemplate . '/inc/AdmTplStart.php';
?>

<div class="container mt-5">
    <div class="row justify-content-center">
        <div class="col-md-6">
            <div class="card border-0 shadow-sm" style="border-radius: 15px;">
                <div class="card-body p-4 text-center">
                    <h5 class="card-title mb-4">Carica Registro Excel</h5>

                    <form action="upload-handler.php" method="POST" enctype="multipart/form-data" id="upload-form">
                        <div id="drop-zone" class="drop-zone mb-4">
                            <i class="bi bi-file-earmark-excel flex-shrink-0 mb-3 text-primary" style="font-size: 2.5rem;"></i>
                            <p class="mb-2 fw-bold">Trascina il file qui</p>
                            <p class="text-muted small">oppure clicca per selezionarlo dal computer</p>
                            <input type="file" name="registro_excel" id="file-input" class="file-input" accept=".xlsx, .xls" required>
                        </div>

                        <div id="file-info" class="mb-3 d-none">
                            <span class="badge bg-light text-dark p-2 border">
                                <i class="bi bi-check-circle-fill text-success me-2"></i>
                                <span id="file-name">Nomefile.xlsx</span>
                            </span>
                        </div>

                        <div class="d-grid">
                            <button type="submit" class="btn btn-primary btn-upload py-2">
                                <i class="bi bi-cloud-arrow-up-fill me-2"></i> Carica ed Elabora
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>

<?
require_once $pathTemplate . "/inc/AdmTplEnd-1.php";
?>

<script src="/easyAdmin-php/admin/includes/js/file-drag-and-drop.js"></script>

<?
require_once $pathTemplate . "/inc/AdmTplEnd-2.php";
?>