<?

use App\Core\Http\Cookie;
use App\Core\Config\ConfigHandler;

$Cookie = Cookie::getInstance(); // Istanza della classe Cnf per la gestione dei file di configurazione
$Cnf = ConfigHandler::getInstance();

$menuPosiz = 9;
$stileMenu = "navbar-nav justify-content-start flex-grow-1 ps-3";
$searchLens = "0";

?>
<ul class="navbar-nav justify-content-start flex-grow-1 ps-3">
    <?php

    //Configurazione generale
    if ($moduloid == 102) {
        // Webmaster
        if ($Cookie->get('tipo', 0) == 100) {
    ?>
            <li class="nav-item dropdown"> <a href="#" class="nav-link link-dark dropdown-toggle" data-bs-toggle="dropdown" role="button" aria-expanded="false">Impostazioni</a>
                <ul class="dropdown-menu">
                    <li class="nav-item"><a class="nav-link link-dark" href="/easyAdmin/config/cnfSitoMod.asp">Configurazione</a></li>
                    <li class="nav-item"><a class="nav-link link-dark" href="/easyAdmin/config/cnfLayoutMod.asp">Layout</a></li>
                    <li class="nav-item"><a class="nav-link link-dark" href="/easyAdmin-php/config/cnflang/index.php">Lingue/Traduzioni</a></li>
                    <li class="nav-item"><a class="nav-link link-dark" href="/easyAdmin/config/MetaTagMod.asp">SEO Generali</a></li>
                </ul>
            </li>
            <li class="nav-item dropdown"> <a href="#" class="nav-link link-dark dropdown-toggle" data-bs-toggle="dropdown" role="button" aria-expanded="false">Struttura sito</a>
                <ul class="dropdown-menu">
                    <li><a class="dropdown-item link-dark" href="/easyAdmin/menu/SezioniMenuMod.asp"><?= $Cnf->get("etiSezioni", cnfFileName: "cnfLang") ?></a></li>
                    <li><a class="dropdown-item link-dark" href="/easyAdmin/menu/MenuMod.asp">Menù</a></li>
                    <li><a class="dropdown-item link-dark" href="/easyAdmin/animazioni/ElencoBannerMod.asp">Slider</a></li>
                </ul>
            </li>
        <?php
        }
        // Gestore
        else {
        ?>
            <li class="nav-item"><a class="nav-link link-dark" href="https://webmail.arubabusiness.it/" target="_blank">WebMail</a></li>
            <li class="nav-item"><a class="nav-link link-dark" href="https://www.aldersoft.com/supporto" target="_blank">Supporto</a></li>
            <li class="nav-item"><a class="nav-link link-dark" href="/easyTop/SEORiepilogo.asp?mod=1"><?= $Cnf->get("etiSEOArchivio", cnfFileName: "cnfLang") ?></a></li>
        <?php
        }
    }

    //easyTOP
    if ($moduloid == 100) {
        ?>
        <li class="nav-item dropdown"><a href="#" class="nav-link link-dark dropdown-toggle" data-bs-toggle="dropdown" role="button" aria-expanded="false">Librerie SEO&nbsp;</a>
            <ul class="dropdown-menu">
                <li><a class="dropdown-item link-dark" href="/easyTop/PresetElenco.asp"><?= $Cnf->get("etiSEOArchivio", cnfFileName: "cnfLang") ?></a></li>
                <li><a class="dropdown-item link-dark" href="/easyTop/IncipitPreset.asp"><?= $Cnf->get("etiSEODescription", cnfFileName: "cnfLang") ?></a></li>
                <li class="divider"></li>
                <li><a class="dropdown-item" href="/easyTop/incrementa/index.php"><strong class="text-danger">Incrementa <?= $Cnf->get("etiSEOArchivi", cnfFileName: "cnfLang") ?> </strong></a></li>

            </ul>
        </li>
        <li class="nav-item"><a class="nav-link link-dark" href="/easyTop/SEORiepilogo.asp">Applicazione&nbsp;SEO</a></li>
        <?php if ($Cookie->get('tipo', 0) === 100): ?>
            <li class="nav-item"> <a class="nav-link link-light bg-danger" href="/easyTop/SEObatch/index.php"> Operazioni SEO batch </a> </li>
        <?php endif; ?>
        <li class="nav-item"><a class="nav-link link-dark" href="/easyTop/CreaSiteMap.asp">Sitemap</a></li>
    <?php
    }
    ?>
    <li class="nav-item"><a class="nav-link link-dark" href="/easyAdmin/dashboard/index.asp">Pannello di Controllo</a></li>
</ul>