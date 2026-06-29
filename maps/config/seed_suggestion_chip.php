<?php
declare(strict_types=1);

require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/bootstrap.php';
// IMPOSTAZIONI DASHBOARD X ADMIN
require_once PATH_SYS_FILE . "dashboard/dashboard_init.php";

use App\Core\Db\DatabaseManager;

try {
    $db = DatabaseManager::getInstance(); // wrapper
    $pdo = $db->getPdo();                 // PDO nativo
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
} catch (Exception $e) {
    http_response_code(500);
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode(['error' => 'DB connection error'], JSON_UNESCAPED_UNICODE);
    exit;
}

/**
 * Seed suggestion_chip + suggestion_chip_region
 * - upsert chip via codice_chip
 * - upsert relazioni via unique (chip_id, regione_id)
 */

header('Content-Type: text/plain; charset=utf-8');

/* =========================================================
 * CONFIG DATI
 * ========================================================= */

$chips = [
    // --- dedicati regione ---
    [
        'codice_chip' => 'regione_abruzzo_autentico',
        'titolo' => 'Abruzzo autentico',
        'prompt_text' => 'Cercami un itinerario tra eremi, borghi di pietra e tratturi storici in Abruzzo.',
        'categoria' => 'STORIA',
        'descrizione_breve' => 'Eremi, transumanza e paesi d’altura.',
        'icona' => 'account_balance',
        'colore_badge' => 'primary',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 90,
        'is_featured' => 1,
    ],
    [
        'codice_chip' => 'regione_basilicata_rupestre',
        'titolo' => 'Basilicata rupestre',
        'prompt_text' => 'Suggeriscimi un percorso tra paesi rupestri, tradizioni lucane e luoghi poco turistici della Basilicata.',
        'categoria' => 'INSOLITO',
        'descrizione_breve' => 'Borghi scavati, paesaggi aspri e memoria contadina.',
        'icona' => 'landscape',
        'colore_badge' => 'dark',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 88,
        'is_featured' => 1,
    ],
    [
        'codice_chip' => 'regione_calabria_bizantina',
        'titolo' => 'Calabria bizantina',
        'prompt_text' => 'Organizzami un itinerario tra borghi bizantini, chiese nascoste e paesaggi interni della Calabria.',
        'categoria' => 'STORIA',
        'descrizione_breve' => 'Influenze greche e luoghi poco battuti.',
        'icona' => 'history_edu',
        'colore_badge' => 'primary',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 89,
        'is_featured' => 1,
    ],
    [
        'codice_chip' => 'regione_campania_segreta',
        'titolo' => 'Campania segreta',
        'prompt_text' => 'Indicami luoghi storici, borghi e tradizioni campane meno conosciuti oltre ai circuiti più turistici.',
        'categoria' => 'INSOLITO',
        'descrizione_breve' => 'Campania interna, riti locali e percorsi originali.',
        'icona' => 'travel_explore',
        'colore_badge' => 'warning',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 92,
        'is_featured' => 1,
    ],
    [
        'codice_chip' => 'regione_emilia_vie_acqua',
        'titolo' => 'Vie d’acqua emiliane',
        'prompt_text' => 'Cercami un viaggio tra città d’arte, canali storici, saline, abbazie e sapori dell’Emilia-Romagna.',
        'categoria' => 'TRADIZIONE',
        'descrizione_breve' => 'Tra acqua, cucina e storia locale.',
        'icona' => 'sailing',
        'colore_badge' => 'info',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 87,
        'is_featured' => 0,
    ],
    [
        'codice_chip' => 'regione_friuli_frontiera',
        'titolo' => 'Frontiera friulana',
        'prompt_text' => 'Suggeriscimi un itinerario tra castelli, città di confine, osterie tradizionali e paesaggi del Friuli-Venezia Giulia.',
        'categoria' => 'TRADIZIONE',
        'descrizione_breve' => 'Confini, vini e culture intrecciate.',
        'icona' => 'castle',
        'colore_badge' => 'secondary',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 86,
        'is_featured' => 0,
    ],
    [
        'codice_chip' => 'regione_lazio_arcaico',
        'titolo' => 'Lazio arcaico',
        'prompt_text' => 'Proponimi un percorso nel Lazio tra necropoli, vie consolari, borghi e luoghi storici meno conosciuti.',
        'categoria' => 'STORIA',
        'descrizione_breve' => 'Etruschi, strade romane e paesi antichi.',
        'icona' => 'account_balance',
        'colore_badge' => 'danger',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 93,
        'is_featured' => 1,
    ],
    [
        'codice_chip' => 'regione_liguria_verticale',
        'titolo' => 'Liguria verticale',
        'prompt_text' => 'Cercami borghi liguri arroccati, sentieri tra fasce, santuari e luoghi con vista mare ma poco affollati.',
        'categoria' => 'RELAX',
        'descrizione_breve' => 'Liguria di crinale, pietra e mare.',
        'icona' => 'terrain',
        'colore_badge' => 'success',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 94,
        'is_featured' => 1,
    ],
    [
        'codice_chip' => 'regione_lombardia_nascosta',
        'titolo' => 'Lombardia nascosta',
        'prompt_text' => 'Indicami un itinerario lombardo tra villaggi storici, abbazie, laghi minori e tradizioni locali autentiche.',
        'categoria' => 'INSOLITO',
        'descrizione_breve' => 'Non solo Milano e laghi celebri.',
        'icona' => 'location_city',
        'colore_badge' => 'primary',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 88,
        'is_featured' => 0,
    ],
    [
        'codice_chip' => 'regione_marche_silenziose',
        'titolo' => 'Marche silenziose',
        'prompt_text' => 'Suggeriscimi un viaggio nelle Marche tra borghi collinari, teatri storici, abbazie e paesaggi agricoli.',
        'categoria' => 'RELAX',
        'descrizione_breve' => 'Piccoli centri, arte diffusa e quiete.',
        'icona' => 'theater_comedy',
        'colore_badge' => 'warning',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 90,
        'is_featured' => 1,
    ],
    [
        'codice_chip' => 'regione_molise_raccontare',
        'titolo' => 'Molise da raccontare',
        'prompt_text' => 'Cercami luoghi storici, tratturi, borghi e tradizioni artigiane del Molise che meritano un viaggio dedicato.',
        'categoria' => 'INSOLITO',
        'descrizione_breve' => 'Un Molise da scoprire con calma.',
        'icona' => 'auto_stories',
        'colore_badge' => 'dark',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 91,
        'is_featured' => 1,
    ],
    [
        'codice_chip' => 'regione_piemonte_corte_collina',
        'titolo' => 'Piemonte di corte e collina',
        'prompt_text' => 'Proponimi un itinerario in Piemonte tra residenze storiche, borghi, colline e tradizioni enogastronomiche.',
        'categoria' => 'FOOD & WINE',
        'descrizione_breve' => 'Tra corti sabaude, vigne e paesi eleganti.',
        'icona' => 'wine_bar',
        'colore_badge' => 'danger',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 92,
        'is_featured' => 1,
    ],
    [
        'codice_chip' => 'regione_puglia_oltre_mare',
        'titolo' => 'Puglia oltre il mare',
        'prompt_text' => 'Indicami un percorso in Puglia tra borghi bianchi, vie dell’olio, masserie storiche e paesaggi rurali.',
        'categoria' => 'TRADIZIONE',
        'descrizione_breve' => 'Ulivi, pietra chiara e cultura contadina.',
        'icona' => 'agriculture',
        'colore_badge' => 'success',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 93,
        'is_featured' => 1,
    ],
    [
        'codice_chip' => 'regione_sardegna_ancestrale',
        'titolo' => 'Sardegna ancestrale',
        'prompt_text' => 'Suggeriscimi un itinerario in Sardegna tra nuraghi, paesi dell’interno, tradizioni e luoghi fuori stagione.',
        'categoria' => 'STORIA',
        'descrizione_breve' => 'Nuraghi, memoria e territori interni.',
        'icona' => 'museum',
        'colore_badge' => 'dark',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 95,
        'is_featured' => 1,
    ],
    [
        'codice_chip' => 'regione_sicilia_stratificata',
        'titolo' => 'Sicilia stratificata',
        'prompt_text' => 'Organizzami un viaggio in Sicilia tra città storiche, siti antichi, borghi e tradizioni gastronomiche regionali.',
        'categoria' => 'STORIA',
        'descrizione_breve' => 'Una Sicilia di epoche sovrapposte.',
        'icona' => 'temple_buddhist',
        'colore_badge' => 'warning',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 95,
        'is_featured' => 1,
    ],
    [
        'codice_chip' => 'regione_toscana_laterale',
        'titolo' => 'Toscana laterale',
        'prompt_text' => 'Cercami un itinerario in Toscana tra pievi, necropoli, borghi minori, strade bianche e artigianato locale.',
        'categoria' => 'STORIA',
        'descrizione_breve' => 'Toscana meno ovvia, tra storia e paesaggio.',
        'icona' => 'church',
        'colore_badge' => 'primary',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 96,
        'is_featured' => 1,
    ],
    [
        'codice_chip' => 'regione_trentino_valle',
        'titolo' => 'Trentino-Alto Adige di valle',
        'prompt_text' => 'Indicami luoghi autentici in Trentino-Alto Adige tra masi storici, pievi, vallate e tradizioni locali.',
        'categoria' => 'RELAX',
        'descrizione_breve' => 'Masi, legno e paesaggi alpini.',
        'icona' => 'cabin',
        'colore_badge' => 'info',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 89,
        'is_featured' => 0,
    ],
    [
        'codice_chip' => 'regione_umbria_monastica',
        'titolo' => 'Umbria monastica',
        'prompt_text' => 'Suggeriscimi un percorso umbro tra abbazie, borghi, spiritualità e paesaggi agricoli poco turistici.',
        'categoria' => 'TRADIZIONE',
        'descrizione_breve' => 'Silenzio, pietra e spiritualità.',
        'icona' => 'self_improvement',
        'colore_badge' => 'secondary',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 92,
        'is_featured' => 1,
    ],
    [
        'codice_chip' => 'regione_valledaosta_storica',
        'titolo' => 'Valle d’Aosta storica',
        'prompt_text' => 'Cercami un itinerario in Valle d’Aosta tra castelli, villaggi alpini, vie storiche e tradizioni locali.',
        'categoria' => 'STORIA',
        'descrizione_breve' => 'Fortificazioni e cultura di montagna.',
        'icona' => 'fort',
        'colore_badge' => 'primary',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 88,
        'is_featured' => 0,
    ],
    [
        'codice_chip' => 'regione_veneto_terraferma',
        'titolo' => 'Veneto di terraferma',
        'prompt_text' => 'Indicami un viaggio nel Veneto tra ville venete, borghi murati, tradizioni artigiane e paesaggi d’acqua.',
        'categoria' => 'TRADIZIONE',
        'descrizione_breve' => 'Terraferma, ville e città murate.',
        'icona' => 'villa',
        'colore_badge' => 'success',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 91,
        'is_featured' => 1,
    ],

    // --- globali ---
    [
        'codice_chip' => 'global_borghi_poco_affollati',
        'titolo' => 'Borghi poco affollati',
        'prompt_text' => 'Quali sono i borghi meno affollati ma più suggestivi della regione, con identità storica forte?',
        'categoria' => 'RELAX',
        'descrizione_breve' => 'Paesi autentici lontani dai circuiti più affollati.',
        'icona' => 'holiday_village',
        'colore_badge' => 'success',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 80,
        'is_featured' => 1,
    ],
    [
        'codice_chip' => 'global_strade_gusto_locale',
        'titolo' => 'Strade del gusto locale',
        'prompt_text' => 'Cercami esperienze autentiche tra prodotti tipici, piccoli produttori, mercati e cucina tradizionale regionale.',
        'categoria' => 'FOOD & WINE',
        'descrizione_breve' => 'Sapori locali e filiere territoriali.',
        'icona' => 'restaurant',
        'colore_badge' => 'danger',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 82,
        'is_featured' => 1,
    ],
    [
        'codice_chip' => 'global_weekend_storia_paesaggio',
        'titolo' => 'Weekend tra storia e paesaggio',
        'prompt_text' => 'Organizzami un weekend che unisca luoghi storici, natura e piccoli centri della regione.',
        'categoria' => 'WEEKEND',
        'descrizione_breve' => 'Una sintesi equilibrata tra cultura e territorio.',
        'icona' => 'map',
        'colore_badge' => 'primary',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 78,
        'is_featured' => 0,
    ],
    [
        'codice_chip' => 'global_luoghi_insoliti',
        'titolo' => 'Luoghi insoliti da raccontare',
        'prompt_text' => 'Indicami luoghi curiosi, storici o poco noti della regione che abbiano una storia interessante da raccontare.',
        'categoria' => 'INSOLITO',
        'descrizione_breve' => 'Spunti originali, locali e non banali.',
        'icona' => 'lightbulb',
        'colore_badge' => 'warning',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 84,
        'is_featured' => 1,
    ],

    // --- multi-regione ---
    [
        'codice_chip' => 'tema_vie_etrusche',
        'titolo' => 'Vie etrusche',
        'prompt_text' => 'Suggeriscimi un itinerario tra siti etruschi, musei locali, necropoli e paesaggi storici.',
        'categoria' => 'STORIA',
        'descrizione_breve' => 'Percorsi legati al mondo etrusco.',
        'icona' => 'account_balance',
        'colore_badge' => 'dark',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 86,
        'is_featured' => 0,
    ],
    [
        'codice_chip' => 'tema_castelli_confine',
        'titolo' => 'Italia dei castelli di confine',
        'prompt_text' => 'Indicami castelli, fortificazioni e città murate vicine a confini storici o zone di passaggio.',
        'categoria' => 'STORIA',
        'descrizione_breve' => 'Difese, frontiere e storia politica.',
        'icona' => 'castle',
        'colore_badge' => 'secondary',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 83,
        'is_featured' => 0,
    ],
    [
        'codice_chip' => 'tema_vie_transumanza',
        'titolo' => 'Vie della transumanza',
        'prompt_text' => 'Cercami un percorso lungo antichi tratturi, paesi pastorali e tradizioni legate alla transumanza.',
        'categoria' => 'TRADIZIONE',
        'descrizione_breve' => 'Pastorizia, cammini e memoria rurale.',
        'icona' => 'hiking',
        'colore_badge' => 'success',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 85,
        'is_featured' => 0,
    ],
    [
        'codice_chip' => 'tema_isole_minori',
        'titolo' => 'Isole minori e arcipelaghi',
        'prompt_text' => 'Suggeriscimi spunti di viaggio legati a isole minori, arcipelaghi, tonnare e paesaggi costieri storici.',
        'categoria' => 'MARE',
        'descrizione_breve' => 'Piccole isole, memoria marittima e costa.',
        'icona' => 'waves',
        'colore_badge' => 'info',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 82,
        'is_featured' => 0,
    ],
    [
        'codice_chip' => 'tema_abbazie_silenzio',
        'titolo' => 'Abbazie e luoghi del silenzio',
        'prompt_text' => 'Indicami abbazie, eremi, pievi e luoghi di quiete immersi nel paesaggio storico della regione.',
        'categoria' => 'SPIRITUALITÀ',
        'descrizione_breve' => 'Architetture sacre e paesaggi contemplativi.',
        'icona' => 'church',
        'colore_badge' => 'secondary',
        'stato' => 'active',
        'sorgente' => 'editoriale',
        'priority_score' => 87,
        'is_featured' => 0,
    ],
];

/**
 * Relazioni:
 * - dedicated: un chip per una regione
 * - global: chip su tutte le regioni
 * - thematic: chip su sottoinsieme con eventuale prompt_override
 */
$relations = [
    // dedicati
    ['chip' => 'regione_abruzzo_autentico', 'regions' => [['slug' => 'abruzzo', 'ord' => 10]]],
    ['chip' => 'regione_basilicata_rupestre', 'regions' => [['slug' => 'basilicata', 'ord' => 10]]],
    ['chip' => 'regione_calabria_bizantina', 'regions' => [['slug' => 'calabria', 'ord' => 10]]],
    ['chip' => 'regione_campania_segreta', 'regions' => [['slug' => 'campania', 'ord' => 10]]],
    ['chip' => 'regione_emilia_vie_acqua', 'regions' => [['slug' => 'emilia-romagna', 'ord' => 10]]],
    ['chip' => 'regione_friuli_frontiera', 'regions' => [['slug' => 'friuli-venezia-giulia', 'ord' => 10]]],
    ['chip' => 'regione_lazio_arcaico', 'regions' => [['slug' => 'lazio', 'ord' => 10]]],
    ['chip' => 'regione_liguria_verticale', 'regions' => [['slug' => 'liguria', 'ord' => 10]]],
    ['chip' => 'regione_lombardia_nascosta', 'regions' => [['slug' => 'lombardia', 'ord' => 10]]],
    ['chip' => 'regione_marche_silenziose', 'regions' => [['slug' => 'marche', 'ord' => 10]]],
    ['chip' => 'regione_molise_raccontare', 'regions' => [['slug' => 'molise', 'ord' => 10]]],
    ['chip' => 'regione_piemonte_corte_collina', 'regions' => [['slug' => 'piemonte', 'ord' => 10]]],
    ['chip' => 'regione_puglia_oltre_mare', 'regions' => [['slug' => 'puglia', 'ord' => 10]]],
    ['chip' => 'regione_sardegna_ancestrale', 'regions' => [['slug' => 'sardegna', 'ord' => 10]]],
    ['chip' => 'regione_sicilia_stratificata', 'regions' => [['slug' => 'sicilia', 'ord' => 10]]],
    ['chip' => 'regione_toscana_laterale', 'regions' => [['slug' => 'toscana', 'ord' => 10]]],
    ['chip' => 'regione_trentino_valle', 'regions' => [['slug' => 'trentino-alto-adige', 'ord' => 10]]],
    ['chip' => 'regione_umbria_monastica', 'regions' => [['slug' => 'umbria', 'ord' => 10]]],
    ['chip' => 'regione_valledaosta_storica', 'regions' => [['slug' => 'valle-d-aosta', 'ord' => 10]]],
    ['chip' => 'regione_veneto_terraferma', 'regions' => [['slug' => 'veneto', 'ord' => 10]]],

    // globali
    ['chip' => 'global_borghi_poco_affollati', 'all' => true, 'ord' => 20],
    ['chip' => 'global_strade_gusto_locale', 'all' => true, 'ord' => 30],
    ['chip' => 'global_weekend_storia_paesaggio', 'all' => true, 'ord' => 40],
    ['chip' => 'global_luoghi_insoliti', 'all' => true, 'ord' => 50],

    // multi-regione
    [
        'chip' => 'tema_vie_etrusche',
        'regions' => [
            [
                'slug' => 'toscana',
                'ord' => 60,
                'prompt_override' => 'Suggeriscimi un itinerario in Toscana tra necropoli etrusche, musei civici, pievi e paesaggi storici.'
            ],
            [
                'slug' => 'lazio',
                'ord' => 60,
                'prompt_override' => 'Cercami nel Lazio siti etruschi, vie antiche, musei territoriali e borghi legati alla storia preromana.'
            ],
            [
                'slug' => 'umbria',
                'ord' => 60,
                'prompt_override' => 'Indicami in Umbria luoghi e percorsi collegati al mondo etrusco, tra colline, necropoli e centri storici.'
            ],
        ]
    ],
    [
        'chip' => 'tema_castelli_confine',
        'regions' => [
            ['slug' => 'valle-d-aosta', 'ord' => 60],
            ['slug' => 'piemonte', 'ord' => 60],
            ['slug' => 'friuli-venezia-giulia', 'ord' => 60],
            ['slug' => 'trentino-alto-adige', 'ord' => 60],
        ]
    ],
    [
        'chip' => 'tema_vie_transumanza',
        'regions' => [
            ['slug' => 'abruzzo', 'ord' => 60],
            ['slug' => 'molise', 'ord' => 60],
            [
                'slug' => 'puglia',
                'ord' => 60,
                'prompt_override' => 'Suggeriscimi un itinerario in Puglia legato ai tratturi, alla pastorizia e ai paesi storici dell’interno.'
            ],
            [
                'slug' => 'basilicata',
                'ord' => 60,
                'prompt_override' => 'Indicami in Basilicata luoghi e paesi legati alla transumanza, ai cammini storici e alla cultura pastorale.'
            ],
        ]
    ],
    [
        'chip' => 'tema_isole_minori',
        'regions' => [
            [
                'slug' => 'toscana',
                'ord' => 60,
                'prompt_override' => 'Cercami spunti di viaggio tra arcipelago toscano, isole minori, torri costiere e memorie marittime.'
            ],
            ['slug' => 'sardegna', 'ord' => 60],
            ['slug' => 'sicilia', 'ord' => 60],
            [
                'slug' => 'campania',
                'ord' => 60,
                'prompt_override' => 'Suggeriscimi un itinerario tra isole campane, approdi storici, torri costiere e tradizioni marinare.'
            ],
        ]
    ],
    [
        'chip' => 'tema_abbazie_silenzio',
        'regions' => [
            ['slug' => 'umbria', 'ord' => 60],
            ['slug' => 'toscana', 'ord' => 60],
            ['slug' => 'lazio', 'ord' => 60],
            ['slug' => 'marche', 'ord' => 60],
            ['slug' => 'abruzzo', 'ord' => 60],
        ]
    ],
];

/* =========================================================
 * HELPERS
 * ========================================================= */

function fetchRegionMap(PDO $pdo): array
{
    $sql = "SELECT regione_id, slug FROM regioni WHERE attiva = 1";
    $st = $pdo->query($sql);

    $out = [];
    while ($row = $st->fetch(PDO::FETCH_ASSOC)) {
        $out[$row['slug']] = (int)$row['regione_id'];
    }

    return $out;
}

function upsertChip(PDO $pdo, array $chip): int
{
    $sql = "
        INSERT INTO suggestion_chip
        (
            codice_chip,
            titolo,
            prompt_text,
            categoria,
            descrizione_breve,
            icona,
            colore_badge,
            stato,
            sorgente,
            priority_score,
            is_featured
        )
        VALUES
        (
            :codice_chip,
            :titolo,
            :prompt_text,
            :categoria,
            :descrizione_breve,
            :icona,
            :colore_badge,
            :stato,
            :sorgente,
            :priority_score,
            :is_featured
        )
        ON DUPLICATE KEY UPDATE
            titolo = VALUES(titolo),
            prompt_text = VALUES(prompt_text),
            categoria = VALUES(categoria),
            descrizione_breve = VALUES(descrizione_breve),
            icona = VALUES(icona),
            colore_badge = VALUES(colore_badge),
            stato = VALUES(stato),
            sorgente = VALUES(sorgente),
            priority_score = VALUES(priority_score),
            is_featured = VALUES(is_featured)
    ";

    $st = $pdo->prepare($sql);
    $st->execute([
        ':codice_chip' => $chip['codice_chip'],
        ':titolo' => $chip['titolo'],
        ':prompt_text' => $chip['prompt_text'],
        ':categoria' => $chip['categoria'],
        ':descrizione_breve' => $chip['descrizione_breve'],
        ':icona' => $chip['icona'],
        ':colore_badge' => $chip['colore_badge'],
        ':stato' => $chip['stato'],
        ':sorgente' => $chip['sorgente'],
        ':priority_score' => (int)$chip['priority_score'],
        ':is_featured' => (int)$chip['is_featured'],
    ]);

    $stId = $pdo->prepare("SELECT chip_id FROM suggestion_chip WHERE codice_chip = :codice_chip LIMIT 1");
    $stId->execute([':codice_chip' => $chip['codice_chip']]);
    $chipId = (int)$stId->fetchColumn();

    if ($chipId <= 0) {
        throw new RuntimeException("Impossibile recuperare chip_id per codice_chip={$chip['codice_chip']}");
    }

    return $chipId;
}

function upsertChipRegion(PDO $pdo, int $chipId, int $regioneId, array $cfg): void
{
    $sql = "
        INSERT INTO suggestion_chip_region
        (
            chip_id,
            regione_id,
            prompt_override,
            titolo_override,
            descrizione_override,
            ordinamento,
            attivo
        )
        VALUES
        (
            :chip_id,
            :regione_id,
            :prompt_override,
            :titolo_override,
            :descrizione_override,
            :ordinamento,
            :attivo
        )
        ON DUPLICATE KEY UPDATE
            prompt_override = VALUES(prompt_override),
            titolo_override = VALUES(titolo_override),
            descrizione_override = VALUES(descrizione_override),
            ordinamento = VALUES(ordinamento),
            attivo = VALUES(attivo)
    ";

    $st = $pdo->prepare($sql);
    $st->execute([
        ':chip_id' => $chipId,
        ':regione_id' => $regioneId,
        ':prompt_override' => $cfg['prompt_override'] ?? null,
        ':titolo_override' => $cfg['titolo_override'] ?? null,
        ':descrizione_override' => $cfg['descrizione_override'] ?? null,
        ':ordinamento' => isset($cfg['ord']) ? (int)$cfg['ord'] : 999,
        ':attivo' => isset($cfg['attivo']) ? (int)$cfg['attivo'] : 1,
    ]);
}

/* =========================================================
 * ESECUZIONE
 * ========================================================= */

try {
    $pdo->beginTransaction();

    $regionMap = fetchRegionMap($pdo);
    if (!$regionMap) {
        throw new RuntimeException('Nessuna regione attiva trovata in tabella regioni.');
    }

    $chipIdMap = [];
    foreach ($chips as $chip) {
        $chipId = upsertChip($pdo, $chip);
        $chipIdMap[$chip['codice_chip']] = $chipId;
        echo "OK CHIP: {$chip['codice_chip']} => chip_id {$chipId}\n";
    }

    foreach ($relations as $rel) {
        $codiceChip = $rel['chip'];

        if (!isset($chipIdMap[$codiceChip])) {
            throw new RuntimeException("Chip non trovato nel seed: {$codiceChip}");
        }

        $chipId = $chipIdMap[$codiceChip];

        if (!empty($rel['all'])) {
            $ord = isset($rel['ord']) ? (int)$rel['ord'] : 999;

            foreach ($regionMap as $slug => $regioneId) {
                upsertChipRegion($pdo, $chipId, $regioneId, [
                    'ord' => $ord,
                    'attivo' => 1,
                ]);
                echo "OK REL: {$codiceChip} -> {$slug}\n";
            }

            continue;
        }

        if (empty($rel['regions']) || !is_array($rel['regions'])) {
            throw new RuntimeException("Configurazione regions mancante per chip {$codiceChip}");
        }

        foreach ($rel['regions'] as $rcfg) {
            $slug = $rcfg['slug'] ?? '';
            if ($slug === '' || !isset($regionMap[$slug])) {
                throw new RuntimeException("Regione non trovata o non attiva: {$slug} per chip {$codiceChip}");
            }

            upsertChipRegion($pdo, $chipId, $regionMap[$slug], $rcfg);
            echo "OK REL: {$codiceChip} -> {$slug}\n";
        }
    }

    $pdo->commit();
    echo "\nSEED COMPLETATO CON SUCCESSO\n";

} catch (Throwable $e) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }

    http_response_code(500);
    echo "\nERRORE SEED:\n";
    echo $e->getMessage() . "\n";
}