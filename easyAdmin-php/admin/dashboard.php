<?php
require_once $_SERVER["DOCUMENT_ROOT"] . '/easyAdmin-php/bootstrap.php';
require_once PATH_SYS_FILE . "dashboard/dashboard_init.php";

$breadCrumbs->add("Dashboard Admin", "/easyAdmin-php/admin/dashboard.php");

$pageTitle = "System Administration";
require_once $pathTemplate . '/inc/AdmTplStart.php';
?>

<div class="container px-4 py-5">
    <div class="d-flex align-items-center justify-content-between mb-5 pb-3 border-bottom text-secondary">
        <div>
            <h3 class="fw-bold text-uppercase mb-1" style="letter-spacing: 1px; color: #334155;">Control Panel</h3>
            <p class="mb-0 font-monospace small">System Management Infrastructure</p>
        </div>
    </div>

    <div class="row g-4">

        <div class="col-xl-4 col-md-6">
            <div class="card rounded-0 border-0 shadow-sm h-100 border-top border-4 border-primary">
                <div class="card-header bg-white border-0 pt-4 px-4 pb-0 text-center text-md-start">
                    <div class="d-inline-block bg-primary text-white p-3 mb-3 shadow-sm">
                        <i class="bi bi-shield-lock fs-3"></i>
                    </div>
                    <h5 class="fw-bold text-uppercase mb-1" style="color: #1e293b;">Gestione Ruoli e Permessi</h5>
                </div>
                <div class="card-body px-4 pt-3 pb-4 d-flex flex-column">
                    <p class="text-muted mb-4 flex-grow-1" style="font-size: 0.9rem; line-height: 1.5;">
                        Gestione granulare dei privilegi utente, configurazione ruoli RBAC e monitoraggio delle sessioni attive sul core di sistema.
                    </p>
                    <div class="mt-auto">
                        <a href="/easyAdmin-php/admin/gestione-rbac" class="btn btn-primary border-2 border-primary rounded-0 w-100 py-2 fw-bold text-uppercase text-dark" style="font-size: 0.7rem;">
                            Gestisci i Permssi <i class="bi bi-arrow-right ms-2"></i>
                        </a>
                    </div>
                </div>
            </div>
        </div>

        <div class="col-xl-4 col-md-6">
            <div class="card rounded-0 border-0 shadow-sm h-100 border-top border-4 border-dark">
                <div class="card-header bg-white border-0 pt-4 px-4 pb-0 text-center text-md-start">
                    <div class="d-inline-block bg-dark text-white p-3 mb-3 shadow-sm">
                        <i class="bi bi-box-seam fs-3"></i>
                    </div>
                    <h5 class="fw-bold text-uppercase mb-1" style="color: #1e293b;">Operazioni di magazzino</h5>
                </div>
                <div class="card-body px-4 pt-3 pb-4 d-flex flex-column">
                    <p class="text-muted mb-4 flex-grow-1" style="font-size: 0.9rem; line-height: 1.5;">
                        Engine per il controllo dello stock, gestione degli ordini d'acquisto e generazione verbali di conformità/lavorazione.
                    </p>
                    <div class="row g-2 mt-auto text-center">
                        <div class="col-12">
                            <a href="/easyAdmin-php/admin/magazzino/gestione-giacenze" class="btn btn-dark border-2 border-dark rounded-0 w-100 py-2 fw-bold text-uppercase text-light" style="font-size: 0.7rem;">Gestisci il Magazzino <i class="bi bi-arrow-right ms-2"></i></a>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <div class="col-xl-4 col-md-6">
            <div class="card rounded-0 border-0 shadow-sm h-100 border-top border-4 border-danger">
                <div class="card-header bg-white border-0 pt-4 px-4 pb-0 text-center text-md-start">
                    <div class="d-inline-block bg-danger text-white p-3 mb-3 shadow-sm">
                        <i class="bi bi-terminal fs-3"></i>
                    </div>
                    <h5 class="fw-bold text-uppercase mb-1" style="color: #1e293b;">API TESTER</h5>
                </div>
                <div class="card-body px-4 pt-3 pb-4 d-flex flex-column">
                    <p class="text-muted mb-4 flex-grow-1" style="font-size: 0.9rem; line-height: 1.5;">
                        Suite diagnostica per il testing degli endpoint API in ambiente protetto e monitoraggio degli eventi di sistema.
                    </p>
                    <div class="mt-auto">
                        <a href="/easyAdmin-php/admin/api-tester" class="btn btn-danger border-2 border-danger rounded-0 w-100 py-2 fw-bold text-uppercase text-dark" style="font-size: 0.7rem;">
                            Vai al tester <i class="bi bi-arrow-right ms-2"></i>
                        </a>
                    </div>
                </div>
            </div>
        </div>

        <div class="col-xl-4 col-md-6">
            <div class="card rounded-0 border-0 shadow-sm h-100 border-top border-4 border-success">
                <div class="card-header bg-white border-0 pt-4 px-4 pb-0 text-center text-md-start">
                    <div class="d-inline-block bg-success text-white p-3 mb-3 shadow-sm">
                        <i class="bi bi-list-columns-reverse fs-3"></i>
                    </div>
                    <h5 class="fw-bold text-uppercase mb-1" style="color: #1e293b;">LOGS EXPLORER</h5>
                </div>
                <div class="card-body px-4 pt-3 pb-4 d-flex flex-column">
                    <p class="text-muted mb-4 flex-grow-1" style="font-size: 0.9rem; line-height: 1.5;">
                        Pannello per l'analisi dei log situati in /easyUp/logs/.
                    </p>
                    <div class="mt-auto">
                        <a href="/easyAdmin-php/admin/logs-explorer" class="btn btn-success border-2 border-success rounded-0 w-100 py-2 fw-bold text-uppercase text-dark" style="font-size: 0.7rem;">
                            Vai all'explorer <i class="bi bi-arrow-right ms-2"></i>
                        </a>
                    </div>
                </div>
            </div>
        </div>

        <div class="col-xl-4 col-md-6">
            <div class="card rounded-0 border-0 shadow-sm h-100 border-top border-4 border-warning">
                <div class="card-header bg-white border-0 pt-4 px-4 pb-0 text-center text-md-start">
                    <div class="d-inline-block bg-warning text-white p-3 mb-3 shadow-sm">
                        <i class="bi bi-google fs-3"></i>
                    </div>
                    <h5 class="fw-bold text-uppercase mb-1" style="color: #1e293b;">ANALISI GOOGLE SEARCH CONSOLE</h5>
                </div>
                <div class="card-body px-4 pt-3 pb-4 d-flex flex-column">
                    <p class="text-muted mb-4 flex-grow-1" style="font-size: 0.9rem; line-height: 1.5;">
                        Analisi dei risultati della Google Search Console.
                    </p>
                    <div class="row g-2 mt-auto text-center">
                        <div class="col">
                            <a href="/easyAdmin-php/admin/analisi-gsc" class="btn btn-warning border-2 border-warning rounded-0 w-100 py-2 fw-bold text-uppercase text-light" style="font-size: 0.7rem;">Vai all'analisi <i class="bi bi-arrow-right ms-2"></i></a>
                        </div>
                    </div>
                </div>
            </div>
        </div>


    </div>
</div>

<?php
require_once $pathTemplate . "/inc/AdmTplEnd-2.php";
?>