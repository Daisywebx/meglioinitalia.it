<?php
$mappaKey = "AIzaSyB7titxJNOZQwiPGgFFmncoVEeQTBN8RLk";

//https://aistudio.google.com/projects
$apiKey = "AIzaSyAF8gL05nxOR_hb30zbkJPVK_pssSHFiLk";

$regioni = [
    'abruzzo' => [
        'nome' => 'Abruzzo',
        'center' => ['lat' => 42.3500, 'lng' => 13.4000],
        'zoom' => 8
    ],
    'basilicata' => [
        'nome' => 'Basilicata',
        'center' => ['lat' => 40.5000, 'lng' => 16.0000],
        'zoom' => 10
    ],
    'calabria' => [
        'nome' => 'Calabria',
        'center' => ['lat' => 39.0000, 'lng' => 16.5000],
        'zoom' => 9
    ],
    'campania' => [
        'nome' => 'Campania',
        'center' => ['lat' => 40.8399, 'lng' => 14.2525],
        'zoom' => 9
    ],
    'emilia-romagna' => [
        'nome' => 'Emilia-Romagna',
        'center' => ['lat' => 44.4949, 'lng' => 11.3426],
        'zoom' => 9
    ],
    'friuli-venezia-giulia' => [
        'nome' => 'Friuli-Venezia Giulia',
        'center' => ['lat' => 45.6495, 'lng' => 13.7768],
        'zoom' => 9
    ],
    'lazio' => [
        'nome' => 'Lazio',
        'center' => ['lat' => 41.9028, 'lng' => 12.4964],
        'zoom' => 10
    ],
    'liguria' => [
        'nome' => 'Liguria',
        'center' => ['lat' => 44.4056, 'lng' => 8.9463],
        'zoom' => 9
    ],
    'lombardia' => [
        'nome' => 'Lombardia',
        'center' => ['lat' => 45.4642, 'lng' => 9.1900],
        'zoom' => 10
    ],
    'marche' => [
        'nome' => 'Marche',
        'center' => ['lat' => 43.6167, 'lng' => 13.5167],
        'zoom' => 10
    ],
    'molise' => [
        'nome' => 'Molise',
        'center' => ['lat' => 41.5577, 'lng' => 14.6592],
        'zoom' => 10
    ],
    'piemonte' => [
        'nome' => 'Piemonte',
        'center' => ['lat' => 45.0703, 'lng' => 7.6869],
        'zoom' => 9
    ],
    'puglia' => [
        'nome' => 'Puglia',
        'center' => ['lat' => 41.1256, 'lng' => 16.8667],
        'zoom' => 9
    ],
    'sardegna' => [
        'nome' => 'Sardegna',
        'center' => ['lat' => 39.2238, 'lng' => 9.1217],
        'zoom' => 8
    ],
    'sicilia' => [
        'nome' => 'Sicilia',
        'center' => ['lat' => 38.1157, 'lng' => 13.3615],
        'zoom' => 8
    ],
    'toscana' => [
        'nome' => 'Toscana',
        'center' => ['lat' => 43.7711, 'lng' => 11.2486],
        'zoom' => 9
    ],
    'trentino-alto-adige' => [
        'nome' => 'Trentino-Alto Adige',
        'center' => ['lat' => 46.4983, 'lng' => 11.3548],
        'zoom' => 9
    ],
    'umbria' => [
        'nome' => 'Umbria',
        'center' => ['lat' => 43.1122, 'lng' => 12.3888],
        'zoom' => 10
    ],
    'valle-d-aosta' => [
        'nome' => "Valle d'Aosta",
        'center' => ['lat' => 45.7370, 'lng' => 7.3201],
        'zoom' => 10
    ],
    'veneto' => [
        'nome' => 'Veneto',
        'center' => ['lat' => 45.4408, 'lng' => 12.3155],
        'zoom' => 9
    ],
];

$alias = [
    'abruzzo' => 'abruzzo',
    'basilicata' => 'basilicata',
    'calabria' => 'calabria',
    'campania' => 'campania',
    'emilia romagna' => 'emilia-romagna',
    'emilia-romagna' => 'emilia-romagna',
    'friuli venezia giulia' => 'friuli-venezia-giulia',
    'friuli-venezia-giulia' => 'friuli-venezia-giulia',
    'lazio' => 'lazio',
    'liguria' => 'liguria',
    'lombardia' => 'lombardia',
    'marche' => 'marche',
    'molise' => 'molise',
    'piemonte' => 'piemonte',
    'puglia' => 'puglia',
    'sardegna' => 'sardegna',
    'sicilia' => 'sicilia',
    'toscana' => 'toscana',
    'trentino alto adige' => 'trentino-alto-adige',
    'trentino-alto adige' => 'trentino-alto-adige',
    'trentino-alto-adige' => 'trentino-alto-adige',
    'trentino' => 'trentino-alto-adige',
    'alto adige' => 'trentino-alto-adige',
    'umbria' => 'umbria',
    "valle d'aosta" => 'valle-d-aosta',
    "valle d’aosta" => 'valle-d-aosta',
    'valle-d-aosta' => 'valle-d-aosta',
    'valdaosta' => 'valle-d-aosta',
    'veneto' => 'veneto',
];

$localitaRegioni = [
    'aosta' => 'valle-d-aosta',
    'courmayeur' => 'valle-d-aosta',
    'cogne' => 'valle-d-aosta',
    'torino' => 'piemonte',
    'alba' => 'piemonte',
    'asti' => 'piemonte',
    'barolo' => 'piemonte',
    'vercelli' => 'piemonte',
    'genova' => 'liguria',
    'la spezia' => 'liguria',
    'portofino' => 'liguria',
    'sanremo' => 'liguria',
    'milano' => 'lombardia',
    'bergamo' => 'lombardia',
    'brescia' => 'lombardia',
    'como' => 'lombardia',
    'mantova' => 'lombardia',
    'trento' => 'trentino-alto-adige',
    'bolzano' => 'trentino-alto-adige',
    'merano' => 'trentino-alto-adige',
    'venezia' => 'veneto',
    'verona' => 'veneto',
    'padova' => 'veneto',
    'treviso' => 'veneto',
    'vicenza' => 'veneto',
    'trieste' => 'friuli-venezia-giulia',
    'udine' => 'friuli-venezia-giulia',
    'gorizia' => 'friuli-venezia-giulia',
    'bologna' => 'emilia-romagna',
    'modena' => 'emilia-romagna',
    'parma' => 'emilia-romagna',
    'ravenna' => 'emilia-romagna',
    'rimini' => 'emilia-romagna',
    'firenze' => 'toscana',
    'siena' => 'toscana',
    'pisa' => 'toscana',
    'lucca' => 'toscana',
    'arezzo' => 'toscana',
    'montalcino' => 'toscana',
    'montepulciano' => 'toscana',
    'chianti' => 'toscana',
    'perugia' => 'umbria',
    'assisi' => 'umbria',
    'orvieto' => 'umbria',
    'terni' => 'umbria',
    'ancona' => 'marche',
    'urbino' => 'marche',
    'pesaro' => 'marche',
    'ascoli piceno' => 'marche',
    'roma' => 'lazio',
    'viterbo' => 'lazio',
    'latina' => 'lazio',
    'rieti' => 'lazio',
    'frascati' => 'lazio',
    'tivoli' => 'lazio',
    'l aquila' => 'abruzzo',
    "l'aquila" => 'abruzzo',
    'pescara' => 'abruzzo',
    'chieti' => 'abruzzo',
    'teramo' => 'abruzzo',
    'campobasso' => 'molise',
    'isernia' => 'molise',
    'napoli' => 'campania',
    'salerno' => 'campania',
    'caserta' => 'campania',
    'avellino' => 'campania',
    'benevento' => 'campania',
    'amalfi' => 'campania',
    'sorrento' => 'campania',
    'bari' => 'puglia',
    'lecce' => 'puglia',
    'taranto' => 'puglia',
    'brindisi' => 'puglia',
    'foggia' => 'puglia',
    'ostuni' => 'puglia',
    'alberobello' => 'puglia',
    'matera' => 'basilicata',
    'potenza' => 'basilicata',
    'maratea' => 'basilicata',
    'catanzaro' => 'calabria',
    'cosenza' => 'calabria',
    'reggio calabria' => 'calabria',
    'tropea' => 'calabria',
    'palermo' => 'sicilia',
    'catania' => 'sicilia',
    'siracusa' => 'sicilia',
    'agrigento' => 'sicilia',
    'trapani' => 'sicilia',
    'taormina' => 'sicilia',
    'cagliari' => 'sardegna',
    'sassari' => 'sardegna',
    'olbia' => 'sardegna',
    'alghero' => 'sardegna',
    'nuoro' => 'sardegna',
];
