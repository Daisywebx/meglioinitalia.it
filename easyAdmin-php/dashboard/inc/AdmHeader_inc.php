<?
/*

Ultima modifica: 08/01/2025
Effettuata da: Silvia

*/


use App\Core\Config\ConfigHandler;

$Cnf = ConfigHandler::getInstance();

if ($moduloid == 100) {
  $modTitolo = "easyTop";
  $modHome = "/easyTop/SEORiepilogo.asp";
}
?>
<header class="g-bg-blue-lineargradient py-3 text-white noprint">
  <div class="<?= $cnfAdminStileGriglia ?> d-flex flex-wrap justify-content-start">
    <div id="nomedominio">
      <a id="sidebarCollapse" class="text-white fs-5 me-3" href="#" title="Menu laterale"><i class="bi bi-layout-sidebar"></i></a>
      <a href="/easyAdmin/dashboard/index.asp" class="fs-4 text-white text-decoration-none"> <?= $Cnf->get('vCDSN') ?></a>
    </div>
  </div>
</header>

<!-- ***** HEADER X LA STAMPA ***** -->
<!-- <div class="headerstampa only4print">
  <div class="container">
    <div class="logo my-3"><img src="/Pagine/sfondi/<?= $logoStampa  ?>" alt="Istituto Idrografico" title="Istituto Idrografico" /></div>
  </div>
</div> -->

<!-- barra di navigazione gialla -->
<nav class="navbar navbar-expand-md sticky-top g-bg-yellow-lineargradient" aria-label="Offcanvas navbar md noprint">
  <div class="container-fluid d-flex flex-wrap">
    <a class="navbar-brand link-dark" href="<?= $modHome ?>"><?= $modTitolo ?></a>
    <button class="navbar-toggler" type="button" data-bs-toggle="offcanvas" data-bs-target="#offcanvasNavbar2"
      aria-controls="offcanvasNavbar2">
      <span class="navbar-toggler-icon"></span>
    </button>
    <div class="offcanvas offcanvas-end" tabindex="-1" id="offcanvasNavbar2"
      aria-labelledby="offcanvasNavbar2Label">
      <div class="offcanvas-header">
        <h5 class="offcanvas-title" id="offcanvasNavbar2Label">Offcanvas</h5>
        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="offcanvas"
          aria-label="<?= $Cnf->get("btnChiudi") ?>"></button>
      </div>
      <div class="offcanvas-body">
        <!--  class="collapse navbar-collapse" -->
        <?php
        // NAVBAR SX
        require_once $pathTemplate . "/nav/navHeader_inc.php";
        ?>
        <!-- NAVBAR DX -->
        <ul class="nav">
          <li class="nav-item"><a class="nav-link link-dark px-2" href="/easyAdmin/logout.asp" title="Cancella i cookies<br><br>Vedi il sito come un utente comune<br>Per ritornare al PdC devi effettuare la login"><i class="bi bi-box-arrow-right"></i><span> Logout</span></a></li>
          <li class="nav-item"><a class="nav-link link-dark px-2" href="/index.asp" title="Esci e vedi il sito<br><br>Mantieni il profilo Admin<br>Riaccedi al PdC senza login"><i class="bi bi-box-arrow-in-right"></i> <span>Uscita temporanea</span></a></li>
        </ul>
      </div><!-- offcanvas-body -->
    </div>
</nav>

<div class="container noprint">
  <?php echo $breadCrumbs->display() ?>
</div>