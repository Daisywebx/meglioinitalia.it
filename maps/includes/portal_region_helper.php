<?php
declare(strict_types=1);


use App\Core\Db\DatabaseManager;
use PDO;
use Throwable;

if (!function_exists('mii_h')) {
    function mii_h(?string $value): string
    {
        return htmlspecialchars((string)$value, ENT_QUOTES, 'UTF-8');
    }
}

if (!function_exists('mii_get_pdo')) {
    function mii_get_pdo(): ?PDO
    {
        try {
            if (!class_exists(DatabaseManager::class)) {
                return null;
            }

            $db = DatabaseManager::getInstance();
            $pdo = $db->getPdo();
            if ($pdo instanceof PDO) {
                $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
                $pdo->setAttribute(PDO::ATTR_DEFAULT_FETCH_MODE, PDO::FETCH_ASSOC);
                return $pdo;
            }
        } catch (Throwable $e) {
            return null;
        }

        return null;
    }
}

if (!function_exists('mii_region_names')) {
    function mii_region_names(array $regioni): array
    {
        $names = [];
        foreach ($regioni as $row) {
            $names[] = (string)($row['nome'] ?? '');
        }
        return array_values(array_filter($names));
    }
}

function portalResolveRegion(array $regioni, array $alias, ?string $rawRegion): array
{
    $r = trim((string)$rawRegion);
    $r = mb_strtolower($r, 'UTF-8');
    $r = preg_replace('/\s+/', ' ', $r);

    if (isset($alias[$r])) {
        $r = $alias[$r];
    }

    if (!isset($regioni[$r])) {
        $r = 'toscana';
    }

    return [
        'slug' => $r,
        'data' => $regioni[$r],
        'nome' => $regioni[$r]['nome'],
    ];
}

function loadPublicSuggestionChips(PDO $pdo, string $regionSlug): array
{
    $sql = "
        SELECT
            sc.chip_id,
            sc.codice_chip,
            COALESCE(scr.titolo_override, sc.titolo) AS titolo,
            COALESCE(scr.descrizione_override, sc.descrizione_breve) AS descrizione_breve,
            COALESCE(scr.prompt_override, sc.prompt_text) AS prompt_text,
            sc.categoria,
            sc.icona,
            sc.colore_badge,
            sc.priority_score,
            sc.is_featured,
            scr.ordinamento
        FROM suggestion_chip_region scr
        INNER JOIN suggestion_chip sc
            ON sc.chip_id = scr.chip_id
        INNER JOIN regioni r
            ON r.regione_id = scr.regione_id
        WHERE r.slug = :slug
          AND r.attiva = 1
          AND scr.attivo = 1
          AND sc.stato = 'active'
        ORDER BY
            scr.ordinamento ASC,
            sc.is_featured DESC,
            sc.priority_score DESC,
            sc.chip_id DESC
    ";

    $st = $pdo->prepare($sql);
    $st->execute([':slug' => $regionSlug]);
    $rows = $st->fetchAll(PDO::FETCH_ASSOC);

    foreach ($rows as &$row) {
        $iconMeta = getChipIconMeta($row['icona'] ?? '');
        $row['icon_glyph'] = $iconMeta['glyph'];
        $row['icon_label'] = $iconMeta['label'];
        $row['badge_class'] = chipColorClass($row['colore_badge'] ?? '');
    }
    unset($row);

    return $rows;
}

function getFallbackSuggestionChips(string $regioneNome): array
{
    $chips = [
        [
            'categoria' => 'ITINERARIO',
            'titolo' => 'Borghi e paesaggi',
            'descrizione_breve' => 'Un percorso tra luoghi identitari e scorci autentici.',
            'prompt_text' => "Pianifica un itinerario tra borghi, paesaggi e luoghi storici meno scontati di {$regioneNome}.",
            'icona' => 'village',
            'colore_badge' => 'primary',
        ],
        [
            'categoria' => 'FOOD & WINE',
            'titolo' => 'Sapori del territorio',
            'descrizione_breve' => 'Prodotti tipici, mercati, cantine e tradizioni locali.',
            'prompt_text' => "Cercami esperienze enogastronomiche autentiche, piccoli produttori e specialità tipiche in {$regioneNome}.",
            'icona' => 'food',
            'colore_badge' => 'success',
        ],
        [
            'categoria' => 'INSOLITO',
            'titolo' => 'Luoghi da raccontare',
            'descrizione_breve' => 'Storie locali, luoghi curiosi e percorsi poco battuti.',
            'prompt_text' => "Indicami luoghi insoliti, ricchi di storia locale e poco turistici in {$regioneNome}.",
            'icona' => 'hidden_gem',
            'colore_badge' => 'warning',
        ],
    ];

    foreach ($chips as &$row) {
        $iconMeta = getChipIconMeta($row['icona'] ?? '');
        $row['icon_glyph'] = $iconMeta['glyph'];
        $row['icon_label'] = $iconMeta['label'];
        $row['badge_class'] = chipColorClass($row['colore_badge'] ?? '');
    }
    unset($row);

    return $chips;
}