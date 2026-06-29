<?php
declare(strict_types=1);

function h(?string $value): string
{
    return htmlspecialchars((string)$value, ENT_QUOTES, 'UTF-8');
}

function getStringFromArray(array $src, string $key, int $maxLen = 10000): string
{
    $value = isset($src[$key]) ? trim((string)$src[$key]) : '';
    return mb_substr($value, 0, $maxLen);
}

function getIntFromArray(array $src, string $key): int
{
    return isset($src[$key]) ? (int)$src[$key] : 0;
}

function normalizeChipCode(string $code): string
{
    $code = trim(mb_strtolower($code, 'UTF-8'));
    $code = preg_replace('/[^a-z0-9_\-]+/u', '_', $code);
    $code = preg_replace('/_+/u', '_', $code);
    return trim((string)$code, '_');
}

function buildDefaultChip(): array
{
    return [
        'chip_id' => 0,
        'codice_chip' => '',
        'titolo' => '',
        'prompt_text' => '',
        'categoria' => '',
        'descrizione_breve' => '',
        'icona' => '',
        'colore_badge' => '',
        'stato' => 'draft',
        'sorgente' => 'editoriale',
        'priority_score' => 0,
        'is_featured' => 0,
    ];
}

function loadAllRegions(PDO $pdo): array
{
    $st = $pdo->query("
        SELECT regione_id, nome, slug
        FROM regioni
        WHERE attiva = 1
        ORDER BY ordinamento ASC, nome ASC
    ");
    return $st->fetchAll(PDO::FETCH_ASSOC);
}

function loadChipById(PDO $pdo, int $chipId): ?array
{
    $st = $pdo->prepare("
        SELECT *
        FROM suggestion_chip
        WHERE chip_id = :chip_id
        LIMIT 1
    ");
    $st->execute([':chip_id' => $chipId]);
    $row = $st->fetch(PDO::FETCH_ASSOC);
    return $row ?: null;
}

function loadChipRegions(PDO $pdo, int $chipId): array
{
    $st = $pdo->prepare("
        SELECT
            r.regione_id,
            r.nome,
            r.slug,
            scr.chip_region_id,
            scr.prompt_override,
            scr.titolo_override,
            scr.descrizione_override,
            scr.ordinamento,
            scr.attivo
        FROM regioni r
        LEFT JOIN suggestion_chip_region scr
            ON scr.regione_id = r.regione_id
           AND scr.chip_id = :chip_id
        WHERE r.attiva = 1
        ORDER BY r.ordinamento ASC, r.nome ASC
    ");
    $st->execute([':chip_id' => $chipId]);
    return $st->fetchAll(PDO::FETCH_ASSOC);
}

function validateChipData(PDO $pdo, array $data, int $chipId): array
{
    $errors = [];

    if ($data['codice_chip'] === '') {
        $errors[] = 'Il codice chip è obbligatorio.';
    }
    if ($data['titolo'] === '') {
        $errors[] = 'Il titolo è obbligatorio.';
    }
    if ($data['prompt_text'] === '') {
        $errors[] = 'Il prompt è obbligatorio.';
    }
    if ($data['categoria'] === '') {
        $errors[] = 'La categoria è obbligatoria.';
    }
    if ($data['stato'] === '') {
        $errors[] = 'Lo stato è obbligatorio.';
    }
    if ($data['sorgente'] === '') {
        $errors[] = 'La sorgente è obbligatoria.';
    }
    if ((int)$data['priority_score'] < 0) {
        $errors[] = 'La priorità non può essere negativa.';
    }

    if ($data['codice_chip'] !== '') {
        $st = $pdo->prepare("
            SELECT chip_id
            FROM suggestion_chip
            WHERE codice_chip = :codice_chip
              AND chip_id <> :chip_id
            LIMIT 1
        ");
        $st->execute([
            ':codice_chip' => $data['codice_chip'],
            ':chip_id' => $chipId,
        ]);

        if ($st->fetchColumn()) {
            $errors[] = 'Esiste già un suggerimento con questo codice chip.';
        }
    }

    return $errors;
}

function saveChip(PDO $pdo, array $data, int $chipId): int
{
    if ($chipId > 0) {
        $st = $pdo->prepare("
            UPDATE suggestion_chip SET
                codice_chip = :codice_chip,
                titolo = :titolo,
                prompt_text = :prompt_text,
                categoria = :categoria,
                descrizione_breve = :descrizione_breve,
                icona = :icona,
                colore_badge = :colore_badge,
                stato = :stato,
                sorgente = :sorgente,
                priority_score = :priority_score,
                is_featured = :is_featured
            WHERE chip_id = :chip_id
        ");
        $st->execute([
            ':codice_chip' => $data['codice_chip'],
            ':titolo' => $data['titolo'],
            ':prompt_text' => $data['prompt_text'],
            ':categoria' => $data['categoria'],
            ':descrizione_breve' => $data['descrizione_breve'],
            ':icona' => $data['icona'],
            ':colore_badge' => $data['colore_badge'],
            ':stato' => $data['stato'],
            ':sorgente' => $data['sorgente'],
            ':priority_score' => $data['priority_score'],
            ':is_featured' => $data['is_featured'],
            ':chip_id' => $chipId,
        ]);
        return $chipId;
    }

    $st = $pdo->prepare("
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
    ");
    $st->execute([
        ':codice_chip' => $data['codice_chip'],
        ':titolo' => $data['titolo'],
        ':prompt_text' => $data['prompt_text'],
        ':categoria' => $data['categoria'],
        ':descrizione_breve' => $data['descrizione_breve'],
        ':icona' => $data['icona'],
        ':colore_badge' => $data['colore_badge'],
        ':stato' => $data['stato'],
        ':sorgente' => $data['sorgente'],
        ':priority_score' => $data['priority_score'],
        ':is_featured' => $data['is_featured'],
    ]);

    return (int)$pdo->lastInsertId();
}

function saveChipRegions(PDO $pdo, int $chipId, array $allRegions, array $postRegions): void
{
    $sqlUpsert = "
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

    $sqlDelete = "
        DELETE FROM suggestion_chip_region
        WHERE chip_id = :chip_id
          AND regione_id = :regione_id
    ";

    $stUpsert = $pdo->prepare($sqlUpsert);
    $stDelete = $pdo->prepare($sqlDelete);

    foreach ($allRegions as $region) {
        $regioneId = (int)$region['regione_id'];
        $cfg = $postRegions[$regioneId] ?? null;
        $selected = is_array($cfg) && !empty($cfg['selected']);

        if ($selected) {
            $stUpsert->execute([
                ':chip_id' => $chipId,
                ':regione_id' => $regioneId,
                ':prompt_override' => (($cfg['prompt_override'] ?? '') !== '' ? trim((string)$cfg['prompt_override']) : null),
                ':titolo_override' => (($cfg['titolo_override'] ?? '') !== '' ? trim((string)$cfg['titolo_override']) : null),
                ':descrizione_override' => (($cfg['descrizione_override'] ?? '') !== '' ? trim((string)$cfg['descrizione_override']) : null),
                ':ordinamento' => isset($cfg['ordinamento']) ? (int)$cfg['ordinamento'] : 999,
                ':attivo' => !empty($cfg['attivo']) ? 1 : 0,
            ]);
        } else {
            $stDelete->execute([
                ':chip_id' => $chipId,
                ':regione_id' => $regioneId,
            ]);
        }
    }
}

function setChipStatus(PDO $pdo, int $chipId, string $status): void
{
    $allowed = ['draft', 'active', 'hidden', 'archived'];
    if (!in_array($status, $allowed, true)) {
        throw new InvalidArgumentException('Stato non valido');
    }

    $st = $pdo->prepare("
        UPDATE suggestion_chip
        SET stato = :stato
        WHERE chip_id = :chip_id
    ");
    $st->execute([
        ':stato' => $status,
        ':chip_id' => $chipId,
    ]);
}

function duplicateChip(PDO $pdo, int $sourceChipId): int
{
    $chip = loadChipById($pdo, $sourceChipId);
    if (!$chip) {
        throw new RuntimeException('Suggerimento sorgente non trovato.');
    }

    $baseCode = normalizeChipCode((string)$chip['codice_chip']) . '_copy';
    $newCode = $baseCode;
    $i = 2;

    $stCheck = $pdo->prepare("SELECT chip_id FROM suggestion_chip WHERE codice_chip = :codice_chip LIMIT 1");
    while (true) {
        $stCheck->execute([':codice_chip' => $newCode]);
        if (!$stCheck->fetchColumn()) {
            break;
        }
        $newCode = $baseCode . '_' . $i;
        $i++;
    }

    $newChip = $chip;
    unset($newChip['chip_id']);
    $newChip['codice_chip'] = $newCode;
    $newChip['titolo'] = (string)$chip['titolo'] . ' (copia)';
    $newChip['stato'] = 'draft';

    $newChipId = saveChip($pdo, $newChip, 0);

    $rows = loadChipRegions($pdo, $sourceChipId);
    $allRegions = loadAllRegions($pdo);
    $allRegionsById = [];
    foreach ($allRegions as $r) {
        $allRegionsById[(int)$r['regione_id']] = $r;
    }

    $postRegions = [];
    foreach ($rows as $row) {
        if ((int)($row['chip_region_id'] ?? 0) > 0) {
            $regioneId = (int)$row['regione_id'];
            $postRegions[$regioneId] = [
                'selected' => 1,
                'attivo' => (int)$row['attivo'] === 1 ? 1 : 0,
                'ordinamento' => ($row['ordinamento'] !== null ? (int)$row['ordinamento'] : 999),
                'titolo_override' => (string)($row['titolo_override'] ?? ''),
                'descrizione_override' => (string)($row['descrizione_override'] ?? ''),
                'prompt_override' => (string)($row['prompt_override'] ?? ''),
            ];
        }
    }

    saveChipRegions($pdo, $newChipId, array_values($allRegionsById), $postRegions);

    return $newChipId;
}

function getChipIconMap(): array
{
    return [
        'castle'       => ['glyph' => 'castle',          'label' => 'Castello'],
        'church'       => ['glyph' => 'church',          'label' => 'Chiesa / Abbazia'],
        'museum'       => ['glyph' => 'museum',          'label' => 'Museo'],
        'monument'     => ['glyph' => 'account_balance', 'label' => 'Monumento / Sito storico'],
        'archaeology'  => ['glyph' => 'history_edu',     'label' => 'Archeologia'],
        'village'      => ['glyph' => 'location_city',   'label' => 'Borgo / Centro storico'],
        'tower'        => ['glyph' => 'home_work',       'label' => 'Torre / Rocca'],
        'palace'       => ['glyph' => 'account_balance', 'label' => 'Palazzo / Villa storica'],
        'legend'       => ['glyph' => 'auto_stories',    'label' => 'Leggende / Racconti'],

        'mountain'     => ['glyph' => 'terrain',         'label' => 'Montagna'],
        'sea'          => ['glyph' => 'waves',           'label' => 'Mare'],
        'lake'         => ['glyph' => 'water',           'label' => 'Lago'],
        'river'        => ['glyph' => 'water',           'label' => 'Fiume'],
        'forest'       => ['glyph' => 'forest',          'label' => 'Bosco'],
        'park'         => ['glyph' => 'park',            'label' => 'Parco naturale'],
        'cave'         => ['glyph' => 'landscape',       'label' => 'Grotta / Paesaggio'],
        'waterfall'    => ['glyph' => 'waterfall_chart', 'label' => 'Cascata'],
        'viewpoint'    => ['glyph' => 'photo_camera',    'label' => 'Belvedere'],
        'sunset'       => ['glyph' => 'wb_twilight',     'label' => 'Tramonto'],

        'walk'         => ['glyph' => 'directions_walk', 'label' => 'Passeggiata'],
        'hiking'       => ['glyph' => 'hiking',          'label' => 'Trekking / Sentiero'],
        'bike'         => ['glyph' => 'directions_bike', 'label' => 'Bici'],
        'trail'        => ['glyph' => 'route',           'label' => 'Percorso / Traccia'],
        'pilgrimage'   => ['glyph' => 'conversion_path', 'label' => 'Cammino spirituale'],
        'route'        => ['glyph' => 'route',           'label' => 'Itinerario'],

        'food'         => ['glyph' => 'restaurant',      'label' => 'Cucina locale'],
        'wine'         => ['glyph' => 'wine_bar',        'label' => 'Vino / Cantine'],
        'olive_oil'    => ['glyph' => 'nutrition',       'label' => 'Olio'],
        'market'       => ['glyph' => 'storefront',      'label' => 'Mercato / Botteghe'],
        'bakery'       => ['glyph' => 'bakery_dining',   'label' => 'Forno / Panificio'],
        'sweets'       => ['glyph' => 'cake',            'label' => 'Dolci'],
        'cheese'       => ['glyph' => 'lunch_dining',    'label' => 'Formaggi'],

        'beach'        => ['glyph' => 'beach_access',    'label' => 'Spiaggia'],
        'boat'         => ['glyph' => 'sailing',         'label' => 'Barca / Navigazione'],
        'island'       => ['glyph' => 'travel',          'label' => 'Isola / Arcipelago'],
        'relax'        => ['glyph' => 'spa',             'label' => 'Relax / Benessere'],
        'festival'     => ['glyph' => 'celebration',     'label' => 'Festa / Evento'],
        'artisan'      => ['glyph' => 'handyman',        'label' => 'Artigianato'],
        'photography'  => ['glyph' => 'photo_camera',    'label' => 'Fotografia'],
        'train'        => ['glyph' => 'train',           'label' => 'Treno / Ferrovia storica'],
        'hidden_gem'   => ['glyph' => 'diamond',         'label' => 'Luogo nascosto'],
        'unusual'      => ['glyph' => 'flare',           'label' => 'Insolito / Curioso'],

        'spirituality' => ['glyph' => 'self_improvement','label' => 'Spiritualità'],
        'sanctuary'    => ['glyph' => 'church',          'label' => 'Santuario'],
        'tradition'    => ['glyph' => 'theater_comedy',  'label' => 'Tradizione locale'],
    ];
}

function getChipIconMeta(?string $iconKey): array
{
    $iconKey = trim((string)$iconKey);
    $map = getChipIconMap();

    if ($iconKey !== '' && isset($map[$iconKey])) {
        return $map[$iconKey];
    }

    return [
        'glyph' => 'sell',
        'label' => ($iconKey !== '' ? $iconKey : 'Icona'),
    ];
}

function getChipIconOptions(): array
{
    return [
        'Storia e cultura' => [
            'castle' => 'Castello',
            'church' => 'Chiesa / Abbazia',
            'museum' => 'Museo',
            'monument' => 'Monumento / Sito storico',
            'archaeology' => 'Archeologia',
            'village' => 'Borgo / Centro storico',
            'tower' => 'Torre / Rocca',
            'palace' => 'Palazzo / Villa storica',
            'legend' => 'Leggende / Racconti',
        ],
        'Natura e paesaggio' => [
            'mountain' => 'Montagna',
            'sea' => 'Mare',
            'lake' => 'Lago',
            'river' => 'Fiume',
            'forest' => 'Bosco',
            'park' => 'Parco naturale',
            'cave' => 'Grotta / Paesaggio',
            'waterfall' => 'Cascata',
            'viewpoint' => 'Belvedere',
            'sunset' => 'Tramonto',
        ],
        'Cammini e outdoor' => [
            'walk' => 'Passeggiata',
            'hiking' => 'Trekking / Sentiero',
            'bike' => 'Bici',
            'trail' => 'Percorso / Traccia',
            'pilgrimage' => 'Cammino spirituale',
            'route' => 'Itinerario',
        ],
        'Food & Wine' => [
            'food' => 'Cucina locale',
            'wine' => 'Vino / Cantine',
            'olive_oil' => 'Olio',
            'market' => 'Mercato / Botteghe',
            'bakery' => 'Forno / Panificio',
            'sweets' => 'Dolci',
            'cheese' => 'Formaggi',
        ],
        'Mare, relax, esperienze' => [
            'beach' => 'Spiaggia',
            'boat' => 'Barca / Navigazione',
            'island' => 'Isola / Arcipelago',
            'relax' => 'Relax / Benessere',
            'festival' => 'Festa / Evento',
            'artisan' => 'Artigianato',
            'photography' => 'Fotografia',
            'train' => 'Treno / Ferrovia storica',
            'hidden_gem' => 'Luogo nascosto',
            'unusual' => 'Insolito / Curioso',
        ],
        'Spiritualità e tradizione' => [
            'spirituality' => 'Spiritualità',
            'sanctuary' => 'Santuario',
            'tradition' => 'Tradizione locale',
        ],
    ];
}

function chipColorClass(?string $color): string
{
    $allowed = ['primary', 'secondary', 'success', 'danger', 'warning', 'info', 'dark'];
    return in_array((string)$color, $allowed, true) ? (string)$color : 'secondary';
}