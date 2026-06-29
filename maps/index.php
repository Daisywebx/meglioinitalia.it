<?php

declare(strict_types=1);

require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/bootstrap.php';
require_once __DIR__ . '/config/config.php';
require_once __DIR__ . '/includes/portal_region_helper.php';
require_once __DIR__ . '/includes/suggestion_chip_helper.php';

if (empty($_SESSION['maps_csrf_token'])) {
    $_SESSION['maps_csrf_token'] = bin2hex(random_bytes(32));
}

// Database connection
use App\Core\Db\DatabaseManager;

try {
    $db = DatabaseManager::getInstance();
    $pdo = $db->getPdo();
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
} catch (Exception $e) {
    http_response_code(500);
    echo 'DB connection error';
    exit;
}

$pdo = mii_get_pdo();
$resolved = portalResolveRegion($regioni, $alias, $_GET['r'] ?? 'toscana');
$r = $resolved['slug'];
$regioneData = $resolved['data'];
$regione = $resolved['nome'];

$suggestionChips = [];

if (isset($pdo) && $pdo instanceof PDO) {
    try {
        $suggestionChips = loadPublicSuggestionChips($pdo, $r);
    } catch (Throwable $e) {
        $suggestionChips = [];
    }
}
if (!$suggestionChips) {
    $suggestionChips = getFallbackSuggestionChips($regione);
}

if (!empty($suggestionChips)) {
    usort($suggestionChips, static function ($a, $b) {
        return ((int)($b['is_featured'] ?? 0) <=> (int)($a['is_featured'] ?? 0));
    });

    $featured = array_values(array_filter($suggestionChips, static fn($x) => !empty($x['is_featured'])));
    $others   = array_values(array_filter($suggestionChips, static fn($x) => empty($x['is_featured'])));

    shuffle($featured);
    shuffle($others);

    $suggestionChips = array_slice(array_merge($featured, $others), 0, 3);
}

$regioniNomi = mii_region_names($regioni);

$portalConfig = [
    'regione' => $regione,
    'regionSlug' => $r,
    'center' => $regioneData['center'],
    'zoom' => (int)$regioneData['zoom'],
    'apiUrl' => 'api-mappa.php',
    'regioniNomi' => $regioniNomi,
    'regioniLabels' => array_map(static fn($row) => (string)($row['nome'] ?? ''), $regioni),
    'localitaRegioni' => $localitaRegioni ?? [],
    'csrfToken' => $_SESSION['maps_csrf_token'],
];
?>
<!DOCTYPE html>
<html lang="it">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?= mii_h($regione) ?>MeglioInItalia - Percorsi</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://fonts.googleapis.com/icon?family=Material+Icons">
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@24,400,0,0">
    <link rel="stylesheet" href="/maps/assets/css/style.css?v=1.2.0">
</head>

<body class="region-page">

    <div class="page-shell">

        <header class="portal-topbar glass-card">
            <div class="d-flex align-items-center justify-content-between flex-wrap gap-3">
                <div class="d-flex align-items-center gap-3">
                    <a href="/" class="portal-logo-link" aria-label="Home Meglio Iin Italia">
                        <img src="/pagine/sfondi/LogoTop.png" alt="Meglio in Italia" class="portal-logo">
                    </a>

                    <div class="portal-title-wrap">
                        <div class="small text-muted">Portale Regioni</div>
                        <div class="fw-bold"><?= h($regione) ?></div>
                    </div>
                </div>

                <div class="region-switcher-wrap">
                    <label for="region-switcher" class="form-label mb-1 small fw-semibold">Cambia regione</label>
                    <select id="region-switcher" class="form-select form-select-sm">
                        <?php foreach ($regioni as $slug => $reg): ?>
                            <option value="<?= h($slug) ?>" <?= $slug === $r ? 'selected' : '' ?>>
                                <?= h($reg['nome']) ?>
                            </option>
                        <?php endforeach; ?>
                    </select>
                </div>
            </div>
        </header>

        <header class="region-header-mobile glass-card d-lg-none">
            <div class="d-flex align-items-center gap-2">
                <div class="flex-grow-1">
                    <div class="d-flex align-items-center flex-wrap gap-2">
                        <h1 class="h5 m-0 fw-bold"><?= h($regione) ?></h1>
                        <span class="badge ai-badge">AI Assistant</span>
                    </div>
                    <div class="small text-muted">Esplora itinerari, idee di viaggio e luoghi da scoprire</div>
                </div>
            </div>
        </header>

        <div id="map" class="map-block"></div>

        <div class="overlay-ui container-fluid">

            <div class="row d-none d-lg-block">
                <div class="col-12">
                    <div class="glass-card p-3 d-inline-block">
                        <h2 class="m-0 h4 fw-bold">
                            <?= h($regione) ?>
                            <span class="badge ai-badge ms-2">AI Assistant</span>
                        </h2>
                    </div>
                </div>
            </div>

            <div class="row content-main-row">
                <div class="col-12 col-xl-4 col-lg-5 mb-3">
                    <div class="glass-card p-4 search-widget main-search-card">
                        <h2 class="h5 mb-2 fw-bold">Organizza il tuo viaggio</h2>
                        <p class="small text-muted mb-3">
                            Descrivi il tipo di esperienza che vuoi vivere in <strong><?= h($regione) ?></strong>.
                        </p>

                        <textarea
                            id="ai-input"
                            class="form-control mb-2"
                            rows="4"
                            maxlength="800"
                            placeholder="Es: borghi poco affollati, tradizioni locali, paesaggi panoramici, cantine, siti archeologici..."></textarea>

                        <div id="prompt-help" class="small text-muted mb-3">
                            Più la richiesta è precisa, più l’itinerario sarà utile.
                        </div>

                        <div id="prompt-error" class="alert alert-danger py-2 px-3 small d-none" role="alert"></div>

                        <button id="btn-ai-search" class="btn btn-primary w-100 fw-bold py-2 shadow-sm">
                            <span class="d-flex align-items-center justify-content-center">
                                <span class="material-symbols-outlined me-2">auto_awesome</span>
                                Pianifica con l'AI
                            </span>
                        </button>
                    </div>
                </div>

                <div class="col-12 col-xl-8 col-lg-7 align-self-end">
                    <?php if (!empty($suggestionChips)): ?>
                        <section class="chips-section glass-card p-3 mb-3">
                            <div class="d-flex align-items-center justify-content-between mb-2">
                                <h3 class="h6 m-0 fw-bold">Suggerimenti</h3>
                                <span class="small text-muted">Tocca per compilare la richiesta</span>
                            </div>

                            <?php include __DIR__ . '/partials/suggestion_chips.php'; ?>
                        </section>
                    <?php endif; ?>

                    <section id="itinerary-panel" class="glass-card p-4 d-none">
                        <div class="d-flex justify-content-between align-items-center mb-3 border-bottom pb-2">
                            <h3 class="fw-bold m-0 d-flex align-items-center h6">
                                <span class="material-symbols-outlined text-primary me-2">map</span>
                                Il tuo itinerario
                            </h3>
                            <button type="button" id="btn-close-panel" class="btn-close" aria-label="Chiudi"></button>
                        </div>

                        <div id="itinerary-intro" class="small text-dark mb-3" style="font-style: italic; line-height: 1.4;"></div>
                        <div id="itinerary-list" class="list-group list-group-flush bg-transparent"></div>

                        <div class="mt-4 pt-3 border-top">
                            <div class="d-grid gap-2 d-sm-flex flex-sm-wrap">
                                <button id="btn-email-trip" class="btn btn-outline-primary btn-sm d-flex align-items-center justify-content-center">
                                    <span class="material-symbols-outlined fs-6 me-2">mail</span>
                                    Inviati l’itinerario
                                </button>

                                <button id="btn-save-trip" class="btn btn-success btn-sm d-flex align-items-center justify-content-center">
                                    <span class="material-symbols-outlined fs-6 me-2">bookmark</span>
                                    Salva nei preferiti
                                </button>
                            </div>

                            <div id="save-status" class="small mt-2 text-success d-none">
                                Itinerario salvato.
                            </div>
                        </div>
                    </section>
                </div>
            </div>

        </div>
    </div>

    <script>
        window.PORTAL_REGION_CONFIG = {
            regione: <?= json_encode($regione, JSON_UNESCAPED_UNICODE) ?>,
            regionSlug: <?= json_encode($r, JSON_UNESCAPED_UNICODE) ?>,
            center: <?= json_encode($regioneData['center'], JSON_UNESCAPED_UNICODE) ?>,
            zoom: <?= (int)$regioneData['zoom'] ?>,
            apiUrl: 'api-mappa.php',
            regioniNomi: <?= json_encode(array_values(array_map(fn($x) => $x['nome'], $regioni)), JSON_UNESCAPED_UNICODE) ?>,
            regioniLabels: <?= json_encode(array_map(static fn($x) => (string)($x['nome'] ?? ''), $regioni), JSON_UNESCAPED_UNICODE) ?>,
            localitaRegioni: <?= json_encode($localitaRegioni ?? [], JSON_UNESCAPED_UNICODE) ?>,
            csrfToken: <?= json_encode($_SESSION['maps_csrf_token'], JSON_UNESCAPED_UNICODE) ?>
        };
    </script>
    <script defer src="/maps/assets/js/portal-region.js?v=1.0.1"></script>
    <script async
        src="https://maps.googleapis.com/maps/api/js?key=<?= h($mappaKey) ?>&libraries=places&loading=async&callback=initMap">
    </script>

</body>

</html>
