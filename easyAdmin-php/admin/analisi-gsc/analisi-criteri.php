<?php

require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/bootstrap.php';
require_once PATH_SYS_FILE . "dashboard/dashboard_init.php";

use App\Core\Http\Request;
use App\Core\Http\Csrf;
use App\Repositories\Seo\SeoRepo;
use App\Services\Seo\SeoService;

$csrf_token = Request::post('csrf');
Csrf::assert_csrf($csrf_token);

$breadCrumbs->add("Dashboard Admin", "/easyAdmin-php/admin/dashboard.php");
$breadCrumbs->add("Gestione GSC", "/easyAdmin-php/admin/analisi-gsc");
$breadCrumbs->add("Analisi Criteri", "/easyAdmin-php/admin/analisi-gsc/analisi-criteri.php");

$SeoRepo = new SeoRepo();
$SeoService = new SeoService($SeoRepo);

$selectedWords = json_decode(Request::post('selected_words', '[]'), true);
$res = [];


if (!empty($selectedWords)) {
    // Se hai implementato la UNION ALL nel Repository:
    // Questa funzione ora restituisce TUTTI i risultati per TUTTI i criteri in un colpo solo
    // (o puoi mantenere un ciclo sui criteri se preferisci, ma 1 query per criterio è già un salto enorme)
    foreach ($selectedWords as $criterio) {
        $res[$criterio]['titledescr'] = $SeoService->searchCriterioInTitleDescr($criterio);
        $res[$criterio]['content'] = $SeoService->getMapContentIds($criterio);
    }
}

/* var_dump($res); */


// Funzione helper per evidenziare il testo
function highlight($text, $search)
{
    if (empty($search)) return $text;
    return str_ireplace($search, "<mark class='fw-bold px-1 rounded'>$search</mark>", $text);
}

function createSlug($str)
{
    // Trasforma in minuscolo e rimuove spazi ai lati
    $str = strtolower(trim($str));
    // Sostituisce caratteri non alfanumerici con un trattino
    $str = preg_replace('/[^a-z0-9-]/', '-', $str);
    // Rimuove trattini multipli
    return preg_replace('/-+/', '-', $str);
}


require_once PATH_TEMPLATE . 'inc/AdmTplStart.php';

?>

<div class="container py-4 bg-light min-vh-100">
    <?php foreach ($res as $criterio => $data): ?>
        <div class="card shadow-sm border-0 mb-5">
            <div class="card-header bg-dark py-3 px-4">
                <h5 class="mb-0 text-white fw-light">
                    Risultati per: <span class="fw-bold text-uppercase"><?= htmlspecialchars($criterio) ?></span>
                </h5>
            </div>

            <div class="card-body p-3">
                <?php
                // 1. Identifichiamo TUTTI i moduli che hanno prodotto risultati (sia SEO che Content)
                $tuttiModuli = array_unique(array_merge(
                    array_keys($data['titledescr'] ?? []),
                    array_keys($data['content'] ?? [])
                ));

                foreach ($tuttiModuli as $nomeModulo):
                    $labelModulo = $SeoService->moduli[$nomeModulo] ?? $nomeModulo;
                ?>
                    <div class="mb-4 border rounded-3 overflow-hidden">
                        <div class="bg-primary bg-opacity-10 px-3 py-2 border-bottom">
                            <h6 class="mb-0 fw-bold text-primary text-uppercase small"><?= $labelModulo ?></h6>
                        </div>

                        <?php
                        // 2. Identifichiamo tutte le lingue che hanno risultati per questo modulo
                        $tutteLingue = array_unique(array_merge(
                            array_keys($data['titledescr'][$nomeModulo] ?? []),
                            array_keys($data['content'][$nomeModulo] ?? [])
                        ));

                        foreach ($tutteLingue as $indexLang):
                            $nomeLingua = $SeoService->getLangName(intval($indexLang));

                            // Recuperiamo gli ID dalla parte SEO e dalla parte Content
                            $resSEO = $data['titledescr'][$nomeModulo][$indexLang] ?? [];
                            $resContent = $data['content'][$nomeModulo][$indexLang] ?? [];

                            // Creiamo una lista unica di tutti gli ID record da mostrare
                            $idsSEO = array_column($resSEO, 'record_id');
                            $allIds = array_unique(array_merge($idsSEO, $resContent));
                            sort($allIds);
                        ?>
                            <div class="px-3 py-2 bg-light border-bottom d-flex align-items-center">
                                <i class="bi bi-translate me-2 text-muted"></i>
                                <span class="fw-bold small text-secondary"><?= $nomeLingua ?></span>
                            </div>

                            <div class="table-responsive">
                                <table class="table table-hover align-middle mb-0" style="font-size: 0.88rem;">
                                    <thead class="table-light text-muted small">
                                        <tr>
                                            <th class="ps-4" style="width: 80px;">ID</th>
                                            <th style="width: 200px;">Posizione SEO</th>
                                            <th class="text-center" style="width: 100px;">Snippet</th>
                                            <th>Corpo Testo (Content)</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <?php foreach ($allIds as $idValue):
                                            // Cerchiamo l'eventuale oggetto SEO per questo ID
                                            $itemSEO = null;
                                            foreach ($resSEO as $s) {
                                                if ($s['record_id'] == $idValue) {
                                                    $itemSEO = $s;
                                                    break;
                                                }
                                            }

                                            $titleTxt = $itemSEO['title'] ?? '';
                                            $descrTxt = $itemSEO['description'] ?? '';

                                            $inTitle = ($itemSEO && mb_stripos($titleTxt, $criterio) !== false);
                                            $inDescr = ($itemSEO && mb_stripos($descrTxt, $criterio) !== false);
                                            $inContent = in_array($idValue, $resContent);
                                        ?>
                                            <tr>
                                                <td class="ps-4 text-muted">#<?= $idValue ?></td>
                                                <td>
                                                    <?php if ($inTitle): ?>
                                                        <span class="badge bg-info-subtle text-info border border-info-subtle">Title</span>
                                                    <?php endif; ?>
                                                    <?php if ($inDescr): ?>
                                                        <span class="badge bg-success-subtle text-success border border-success-subtle">Meta Descr.</span>
                                                    <?php endif; ?>
                                                    <?php if (!$inTitle && !$inDescr): ?>
                                                        <span class="text-muted small opacity-50 fst-italic">Nessun match SEO</span>
                                                    <?php endif; ?>
                                                </td>
                                                <td class="text-center">
                                                    <?php
                                                    // Mostriamo il pulsante solo se il criterio è stato trovato in Title o Description
                                                    if ($inTitle || $inDescr):
                                                    ?>
                                                        <button type="button"
                                                            class="btn btn-sm btn-outline-primary rounded-circle"
                                                            data-bs-toggle="modal"
                                                            data-bs-target="#snippetModal"
                                                            data-bs-titolo="<?= htmlspecialchars($titleTxt) ?>"
                                                            data-bs-testo="<?= htmlspecialchars($descrTxt) ?>"
                                                            data-bs-modulo="<?= strtolower(str_replace('Mod', '', $nomeModulo)) ?>"
                                                            data-bs-lang="<?= $indexLang ?>"
                                                            data-bs-id="<?= $idValue ?>"
                                                            data-bs-slug="<?= createSlug($titleTxt) ?>"
                                                            data-bs-criterio="<?= htmlspecialchars($criterio) ?>">
                                                            <i class="bi bi-google"></i>
                                                        </button>
                                                    <?php else: ?>
                                                        <i class="bi bi-eye-slash text-muted opacity-25" title="Snippet non disponibile"></i>
                                                    <?php endif; ?>
                                                </td>
                                                <td class="ps-3">
                                                    <?php if ($inContent):
                                                        $viewUrl = $SeoService->getUrlViewModulo($nomeModulo, $idValue);
                                                    ?>
                                                        <div class="d-flex align-items-center justify-content-between">
                                                            <span class="badge bg-success-subtle text-success border border-success-subtle fw-semibold py-1">
                                                                <i class="bi bi-check2-all me-1"></i>Trovato nel modulo <?php echo $SeoService->moduli[$nomeModulo] ?>
                                                            </span>

                                                            <a href="<?= $viewUrl ?>" target="_blank" class="text-decoration-none text-primary small d-flex align-items-center fw-medium transition-link">
                                                                Vai al contenuto
                                                                <i class="bi bi-chevron-right ms-1" style="font-size: 0.7rem;"></i>
                                                            </a>
                                                        </div>
                                                    <?php else: ?>
                                                        <div class="d-flex align-items-center opacity-50">
                                                            <span class="text-muted small italic">Non presente</span>
                                                        </div>
                                                    <?php endif; ?>
                                                </td>
                                            </tr>
                                        <?php endforeach; ?>
                                    </tbody>
                                </table>
                            </div>
                        <?php endforeach; ?>
                    </div>
                <?php endforeach; ?>
            </div>
        </div>
    <?php endforeach; ?>
</div>

<div class="modal fade" id="snippetModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0">
            <div class="modal-header border-bottom bg-light py-2">
                <small class="modal-title text-uppercase fw-bold text-muted" style="font-size: 0.8rem;">
                    <i class="bi bi-google me-1"></i> Google Snippet Preview
                </small>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>

            <div class="modal-body p-4 bg-white">
                <div class="google-result-container">
                    <div class="mb-3" style="font-size: 14px; color: #202124; font-family: arial, sans-serif;">
                        <span id="modal-modulo-path" style="color: #202124;"></span>
                    </div>

                    <h3 id="modal-titolo-view" class="mt-1 mb-1" style="color: #1a0dab; font-family: 'Segoe UI', arial, sans-serif; font-size: 20px; line-height: 1.3; font-weight: 400;"></h3>

                    <div id="modal-testo-view" style="color: #4d5156; font-size: 14px; line-height: 1.58; font-family: arial, sans-serif;"></div>
                </div>
            </div>

            <div class="text-center py-1 border-top" style="background-color: #75eb97a2;">
                <small style="font-size: 0.7rem;" class="text-primary-emphasis mb-1">
                    <i class="bi bi-info-circle me-1"></i> Evidenziazione attiva per il criterio: <strong><?php echo $criterio; ?></strong>
                </small>
            </div>

            <div class="modal-footer text-center">
                <small class="text-dark-subtle" style="width: 100%">*Questa è un'ipotesi di come verrà visualizzato su Google il tuo snippet</small>
            </div>

        </div>
    </div>
</div>

<style>
    /* Stile per i termini evidenziati dentro il modal */
    #snippetModal mark {
        background-color: #75eb97a2;
        /* Verdino Sergio */
        color: inherit;
        padding: 0 2px;
        border-radius: 2px;
        font-weight: 600;
    }

    .google-result-container:hover #modal-titolo-view {
        text-decoration: underline;
    }
</style>

<?php
require_once PATH_TEMPLATE . 'inc/AdmTplEnd-1.php';
?>

<script>
    snippetModal.addEventListener('show.bs.modal', function(event) {
        const button = event.relatedTarget;

        const titolo = button.getAttribute('data-bs-titolo') || '';
        const testo = button.getAttribute('data-bs-testo') || '';
        const criterio = button.getAttribute('data-bs-criterio') || '';
        const modulo = button.getAttribute('data-bs-modulo') || '';
        const langSigla = button.getAttribute('data-bs-lang') || 'it';
        const rowId = button.getAttribute('data-bs-id') || '0';
        const slug = button.getAttribute('data-bs-slug') || '';

        // Recupero il dominio (es: www.aldersoft.com)
        const domain = "<?php echo $Cnf->get('vCDSN'); ?>";

        // Costruisco l'URL: https://www.dominio.com/it/pages-950/titolo-id-950
        const fullUrl = `https://${domain}/${langSigla}/${modulo}-${rowId}/${slug}-id-${rowId}`;

        // Funzione highlight per evidenziare il criterio
        const highlightText = (str, search) => {
            if (!search) return str;
            const reg = new RegExp(`(${search})`, 'gi');
            // Rimuovi text-dark anche qui
            return str.replace(reg, '<mark class="fw-bold px-1 rounded">$1</mark>');
        };

        // Popolamento dei campi nel Modal
        snippetModal.querySelector('#modal-titolo-view').innerHTML = highlightText(titolo, criterio);
        snippetModal.querySelector('#modal-testo-view').innerHTML = highlightText(testo, criterio);

        // Inserisco l'URL completo
        const pathView = snippetModal.querySelector('#modal-modulo-path');
        pathView.textContent = fullUrl;
    });
</script>

<?php
require_once PATH_TEMPLATE . 'inc/AdmTplEnd-2.php';
?>