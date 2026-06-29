    <?php

    use App\Core\Http\Cookie;

    $Cookie = Cookie::getInstance();

    if ($Cookie->get('tipo', 0) >= 50) {
    ?>
        <div id="editing-bar" class="noprint clearfix">
            <div class="container"><a href="/easyAdmin/dashboard/index.asp" data-bs-toggle="tooltip" data-placement="bottom" title="<?= $etiPdC ?>"><span class="icon"><i class="fas fa-lg fa-cogs" aria-hidden="true"></i></span>&nbsp;&nbsp;<?= $Cookie->get('nick') ?></a>&nbsp;&nbsp;&nbsp;&nbsp;
                <div class="float-end hidden-xs">
                    <?php
                    echo strtoupper($activeLangLabel);
                    //'**** PAGINE
                    if ($moduloid == 1) {
                    ?>
                        <a href="/easyPages/PagesElenco.asp" class="btn btn-sm btn-primary" title="<?= $etiElenco ?>" data-bs-toggle="tooltip" data-placement="bottom"><i class="fas fa-lg fa-list"></i></a>
                        <?php
                        if ($pageid > 0) {
                        ?>
                            <a href="/easyPages/Editor.asp?pageid=<?= $pageid ?>&amp;back=pub" class="btn btn-sm btn-primary" title="<?= $btnModifica ?> &nbsp;<?= $etiPagina ?>" data-bs-toggle="tooltip" data-placement="bottom"><i class="fas fa-lg fa-edit" aria-hidden="true"></i> </a>
                            <a href="/easyPages/PageCanc.asp?pageid=<?= $pageid  ?>&amp;back=pub" class="btn btn-sm btn-danger" title="<?= $btnCancella ?> &nbsp;<?= $etiPagina ?>" data-bs-toggle="tooltip" data-placement="bottom"><i class="fas fa-lg fa-trash-alt"></i></a>
                        <?php
                        }
                        if ($CategoriaCOD > $CategoriaCODNavPred) {
                        ?>
                            <a href="/easyPages/PagesElenco.asp?CategoriaCOD=<?= $CategoriaCOD ?>&amp;back=pub" class="btn btn-sm btn-primary" title="<?= $etiCategoria ?> " data-bs-toggle="tooltip" data-placement="bottom"><i class="fas fa-lg fa-sitemap" aria-hidden="true"></i> </a>
                        <?php
                        }
                        if ($sezioneAttiva > 0) {
                        ?>
                            <a href="/easyAdmin/menu/SezioniMenuTesto.asp?MenuSezPos=<?= $sezioneAttiva ?>&amp;back=pub" class="btn btn-sm btn-primary" title="<?= $btnModifica ?> &nbsp;<?= $etiPagina ?>" data-bs-toggle="tooltip" data-placement="bottom"><i class="fas fa-lg fa-edit" aria-hidden="true"></i> </a>
                        <?php
                        }
                    }
                    //'**** Portale
                    if ($moduloid == 3) {
                        ?>
                        <a href="/easyPortal/ePElenco.asp" class="btn btn-sm btn-primary" title="<?= $etiElenco ?>" data-bs-toggle="tooltip" data-placement="bottom"><i class="fas fa-lg fa-list"></i></a>
                        <?php
                        if ($portaleid > 0) {
                        ?>
                            <a href="/easyPortal/ePMod_Admin.asp?ID=<?= $portaleid ?>&amp;back=pub" class="btn btn-sm btn-primary" title="<?= $btnModifica ?>" data-bs-toggle="tooltip" data-placement="bottom"><i class="fas fa-lg fa-edit" aria-hidden="true"></i> </a>
                            <a href="/easyPortal/MultiPortaleCanc.asp?portaleID=<?= $portaleid  ?>&amp;back=pub" class="btn btn-sm btn-danger" title="<?= $btnCancella ?> &nbsp;<?= $etiPagina ?>" data-bs-toggle="tooltip" data-placement="bottom"><i class="fas fa-lg fa-trash-alt"></i></a>
                    <?php
                        }
                    }
                    ?>
                    <a href="/app/sito/login/logout.php" class="btn  btn-sm btn-warning" title="<?= $etiLogout ?>" data-bs-toggle="tooltip" data-placement="bottom"><i class="fas fa-lg fa-sign-out-alt" aria-hidden="true"></i> </a>
                </div><!--//float-end-->
            </div><!--//container -->
        </div><!--//editing-bar-->
    <?php
    }
