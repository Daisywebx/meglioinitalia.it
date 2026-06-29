<?php

use App\Core\Config\ConfigHandler;
use App\Core\Http\Cookie;

$Cnf = ConfigHandler::getInstance();
$Cookie = Cookie::getInstance();

?>

<footer class="footer mt-auto py-3 bg-light noprint">
   <div class="<?= $cnfAdminStileGriglia ?>">
    <p class="text-muted"><?= $Cookie->get('nick') ?>&nbsp;W<?= $Cookie->get('tipo') ?>&nbsp;ID<?= $Cookie->get('ID') ?>&nbsp;C<?= $Cnf->get('Ccontratto') ?> - ver. 2023.09 bs5.3.1</p>
    <div id="footer-bottom" class="noprint clearfix">
      <div class="row">
        <div class="col-sm-3">Copyright &copy;<?= Date("Y") ?> Aldersoft Web Design&nbsp;</div>
        <div class="col-sm-9">
          <ul id="navlist" class="list-inline">
            <li class="list-inline-item"><a href="/easyAdmin/dashboard/index.asp"><?= $etiPdc ?></a></li>
            <li class="list-inline-item"><a href="https://www.aldersoft.com/supporto" target="_blank"><?= $etiSupporto ?></a></li>
            <li class="list-inline-item last"><a href="#ModalRequisiti" data-bs-toggle="modal" data-bs-target="#ModalRequisiti">Requisiti di sistema</a></li>
          </ul>
        </div>
      </div>
      <!--row-->
    </div>
  </div>
  </footer>
  <div id="ModalRequisiti" class="modal fade" role="dialog">
  <div class="modal-dialog"> 
    <!-- Modal content-->
    <div class="modal-content">
      <div class="modal-header">
        <button type="button" class="btn-close" data-bs-dismiss="modal">&times;</button>
        <h4 class="modal-title">Requisiti di sistema</h4>
      </div>
      <div class="modal-body">
       
        <p><strong>ATTENZIONE !</strong> &nbsp;&nbsp;La gestione del sito prevede l'utilizzo di un PC desktop con una risoluzione monitor di almeno 1440 * 900px e un browser di recente generazione (Chrome, Firefox, Edge, Safari; assolutamente sconsigliato Internet Exlorer).<br>
          Deve essere<strong> abilitata la corretta gestione dei cookies e delle funzionalità Javascript</strong>. </p>
        <ul>
          <li>La gestione tramite tablet o smartphone non consente le complete funzionalità del pannello di controllo.</li>
          <li>Durante le operazioni di verifica il browser <strong>deve tassativamente essere aperto in un'unica finestra</strong> pena possibili malfunzionamenti relativi a permessi e lingue. Se  è necessario usare più finestre, utilizzare browser diversi.</li>
        </ul>
        
      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-light" data-bs-dismiss="modal"><%= BtnChiudi %></button>
      </div>
    </div>
  </div>
  <!--modal-dialog--> 
</div>
<!--ModalRequisiti-->
<div class="overlay"></div>