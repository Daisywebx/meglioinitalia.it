<?php
declare(strict_types=1);

require_once 'config.php';

$r = isset($_GET['r']) ? trim((string)$_GET['r']) : 'toscana';
$r = mb_strtolower($r, 'UTF-8');
$r = preg_replace('/\s+/', ' ', $r);

if (isset($alias[$r])) {
    $r = $alias[$r];
}

if (!isset($regioni[$r])) {
    $r = 'toscana';
}

$regioneData = $regioni[$r];
$regione = $regioneData['nome'];

function h(?string $value): string
{
    return htmlspecialchars((string)$value, ENT_QUOTES, 'UTF-8');
}
?>
<!DOCTYPE html>
<html lang="it">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?= h($regione) ?> - AI - Portale Regioni</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/icon?family=Material+Icons" rel="stylesheet">
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@24,400,0,0">
    <link rel="stylesheet" href="/aps/assets/css/style.css">
</head>
<body>

<div id="map"></div>

<div class="overlay-ui container-fluid">
    <div class="row">
        <div class="col-12">
            <div class="glass-card p-3 d-inline-block">
                <a href="/index.asp"><img src="/pagine/sfondi/LogoTop.png" id="logo" alt="Meglio in Italia" style="height: 30px;" title="Meglio in Italia - Home Page"></a>
                <h2 class="m-0 h4 fw-bold">
                    <?= h($regione) ?>
                    <span class="badge ai-badge ms-2">AI Assistant</span>
                </h2>
            </div>
        </div>
    </div>

    <div class="row flex-grow-1 align-items-center">
        <div class="col-md-5 col-lg-4">
            <div class="glass-card p-4 search-widget">
                <h5 class="mb-3 fw-bold">Organizza il tuo viaggio</h5>

                <textarea
                    id="ai-input"
                    class="form-control mb-2"
                    rows="4"
                    maxlength="800"
                    placeholder="Es: Vorrei fare un tour tra borghi, cantine e panorami..."></textarea>

                <div id="prompt-help" class="small text-muted mb-3">
                    Descrivi il tipo di esperienza che vuoi fare in <strong><?= h($regione) ?></strong>.
                </div>

                <div id="prompt-error" class="alert alert-danger py-2 px-3 small d-none" role="alert"></div>

                <button id="btn-ai-search" class="btn btn-primary w-100 fw-bold py-2 shadow-sm" onclick="handleSearch()">
                    <span class="d-flex align-items-center justify-content-center">
                        <i class="material-icons me-2">auto_awesome</i> Pianifica con l'AI
                    </span>
                </button>
            </div>
        </div>
    </div>

    <div id="itinerary-panel" class="glass-card p-4 d-none">
        <div class="d-flex justify-content-between align-items-center mb-3 border-bottom pb-2">
            <h6 class="fw-bold m-0 d-flex align-items-center">
                <i class="material-icons text-primary me-2">map</i> Il tuo Piano
            </h6>
            <button type="button" class="btn-close" style="font-size: 0.7rem;" onclick="document.getElementById('itinerary-panel').classList.add('d-none')"></button>
        </div>

        <div id="itinerary-intro" class="small text-dark mb-3" style="font-style: italic; line-height: 1.4;"></div>

        <div id="itinerary-list" class="list-group list-group-flush bg-transparent"></div>

        <div class="mt-4 pt-3 border-top">
            <div class="d-grid gap-2">
                <button class="btn btn-outline-primary btn-sm d-flex align-items-center justify-content-center" onclick="sendEmail()">
                    <i class="material-icons fs-6 me-2">email</i> Inviati l'itinerario
                </button>
                <button class="btn btn-success btn-sm d-flex align-items-center justify-content-center" onclick="saveTrip()">
                    <i class="material-icons fs-6 me-2">bookmark</i> Salva nei preferiti
                </button>
            </div>
            <div id="save-status" class="small text-center mt-2 text-success d-none">Itinerario salvato!</div>
        </div>
    </div>

    <div class="row">
        <div class="col-12">
            <div class="suggestions-row">
                <div class="glass-card p-3 suggestion-chip" onclick="fillPrompt('Pianifica un tour di 3 giorni tra borghi, panorami e sapori tipici di <?= h($regione) ?>.')">
                    <small class="text-primary fw-bold">ITINERARIO</small>
                    <p class="small m-0 text-muted">Un viaggio tra luoghi iconici e tappe autentiche.</p>
                </div>
                <div class="glass-card p-3 suggestion-chip" onclick="fillPrompt('Cercami esperienze enogastronomiche, cantine o produttori tipici in <?= h($regione) ?>.')">
                    <small class="text-success fw-bold">FOOD & WINE</small>
                    <p class="small m-0 text-muted">Sapori locali, degustazioni e territorio.</p>
                </div>
                <div class="glass-card p-3 suggestion-chip" onclick="fillPrompt('Quali sono i borghi meno affollati e più suggestivi di <?= h($regione) ?>?')">
                    <small class="text-warning fw-bold">RELAX</small>
                    <p class="small m-0 text-muted">Luoghi più tranquilli e fuori dai circuiti classici.</p>
                </div>
            </div>
        </div>
    </div>
</div>

<script src="https://maps.googleapis.com/maps/api/js?key=<?= h($mappaKey) ?>&libraries=places"></script>

<script>
const APP_REGIONE = <?= json_encode($regione, JSON_UNESCAPED_UNICODE) ?>;
const APP_REGION_SLUG = <?= json_encode($r, JSON_UNESCAPED_UNICODE) ?>;
const APP_REGION_CENTER = <?= json_encode($regioneData['center'], JSON_UNESCAPED_UNICODE) ?>;
const APP_REGION_ZOOM = <?= (int)$regioneData['zoom'] ?>;

const REGIONI_ITALIANE = [
    "abruzzo",
    "basilicata",
    "calabria",
    "campania",
    "emilia-romagna",
    "friuli-venezia-giulia",
    "lazio",
    "liguria",
    "lombardia",
    "marche",
    "molise",
    "piemonte",
    "puglia",
    "sardegna",
    "sicilia",
    "toscana",
    "trentino-alto-adige",
    "umbria",
    "valle-d-aosta",
    "veneto"
];

const REGIONI_NOMI = [
    "Abruzzo",
    "Basilicata",
    "Calabria",
    "Campania",
    "Emilia-Romagna",
    "Friuli-Venezia Giulia",
    "Lazio",
    "Liguria",
    "Lombardia",
    "Marche",
    "Molise",
    "Piemonte",
    "Puglia",
    "Sardegna",
    "Sicilia",
    "Toscana",
    "Trentino-Alto Adige",
    "Umbria",
    "Valle d'Aosta",
    "Veneto"
];

let map;
let markers = [];

function initMap() {
    map = new google.maps.Map(document.getElementById("map"), {
        zoom: APP_REGION_ZOOM,
        center: APP_REGION_CENTER,
        mapTypeId: google.maps.MapTypeId.TERRAIN,
        disableDefaultUI: true,
        zoomControl: true
    });
}

function fillPrompt(text) {
    document.getElementById('ai-input').value = text;
    hidePromptError();
}

function clearMarkers() {
    markers.forEach(m => m.setMap(null));
    markers = [];
}

function escapeHtml(str) {
    return String(str).replace(/[&<>"']/g, function (m) {
        return ({
            '&': '&amp;',
            '<': '&lt;',
            '>': '&gt;',
            '"': '&quot;',
            "'": '&#039;'
        })[m];
    });
}

function showPromptError(msg) {
    const box = document.getElementById('prompt-error');
    box.textContent = msg;
    box.classList.remove('d-none');
}

function hidePromptError() {
    const box = document.getElementById('prompt-error');
    box.textContent = '';
    box.classList.add('d-none');
}

function normalizeText(str) {
    return String(str || '')
        .normalize('NFD')
        .replace(/[\u0300-\u036f]/g, '')
        .toLowerCase()
        .trim();
}

function promptContainsOtherRegions(prompt) {
    const normPrompt = normalizeText(prompt);
    const currentRegion = normalizeText(APP_REGIONE);

    const regioniNormalizzate = REGIONI_NOMI.map(r => normalizeText(r));

    const presenti = regioniNormalizzate.filter(regionName => normPrompt.includes(regionName));
    const altre = presenti.filter(regionName => regionName !== currentRegion);

    return altre;
}

function validatePrompt(prompt) {
    const clean = String(prompt || '').trim();

    if (clean.length === 0) {
        return "Inserisci una richiesta.";
    }

    if (clean.length < 8) {
        return "La richiesta è troppo breve. Descrivi meglio il viaggio che desideri.";
    }

    if (clean.length > 800) {
        return "La richiesta è troppo lunga. Riducila a massimo 800 caratteri.";
    }

    if (/https?:\/\//i.test(clean)) {
        return "Non inserire link nella richiesta.";
    }

    if (/[<>]/.test(clean)) {
        return "La richiesta contiene caratteri non ammessi.";
    }

    const altreRegioni = promptContainsOtherRegions(clean);
    if (altreRegioni.length > 0) {
        return "La richiesta deve riferirsi solo alla regione corrente: " + APP_REGIONE + ".";
    }

    return null;
}

function sendEmail() {
    const intro = document.getElementById('itinerary-intro').innerText;
    const items = document.querySelectorAll('#itinerary-list .list-group-item strong');

    let bodyText = "Ecco l'itinerario creato su MeglioInItalia:\n\n" + intro + "\n\nTAPPE:\n";
    items.forEach((item, index) => {
        bodyText += `${index + 1}. ${item.innerText}\n`;
    });

    const subject = encodeURIComponent("Il mio viaggio in " + APP_REGIONE);
    const mailtoLink = `mailto:?subject=${subject}&body=${encodeURIComponent(bodyText)}`;

    window.location.href = mailtoLink;
}

function saveTrip() {
    const itineraryData = {
        regione: APP_REGIONE,
        descrizione: document.getElementById('itinerary-intro').innerText,
        data: new Date().toLocaleDateString('it-IT')
    };

    localStorage.setItem('ultimo_itinerario', JSON.stringify(itineraryData));

    const status = document.getElementById('save-status');
    status.classList.remove('d-none');
    setTimeout(() => status.classList.add('d-none'), 3000);
}

async function handleSearch() {
    const input = document.getElementById('ai-input');
    const btn = document.getElementById('btn-ai-search');
    const panel = document.getElementById('itinerary-panel');
    const introBox = document.getElementById('itinerary-intro');
    const listBox = document.getElementById('itinerary-list');

    const prompt = input.value.trim();
    const promptError = validatePrompt(prompt);

    if (promptError) {
        showPromptError(promptError);
        input.focus();
        return;
    }

    hidePromptError();

    btn.disabled = true;
    btn.innerHTML = `<span class="spinner-border spinner-border-sm me-2"></span> Analisi...`;

    try {
        const response = await fetch('api-mappa.php', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                prompt: prompt,
                regione: APP_REGIONE
            })
        });

        const data = await response.json();
        console.log("Dati ricevuti:", data);

        if (!response.ok) {
            throw new Error(data.error || "Errore API");
        }

        if (data && Array.isArray(data.itinerario)) {
            clearMarkers();
            const bounds = new google.maps.LatLngBounds();

            introBox.innerText = data.descrizione_generale || "";
            listBox.innerHTML = "";

            data.itinerario.forEach((punto, index) => {
                const lat = parseFloat(punto.lat);
                const lng = parseFloat(punto.lng);

                if (!isNaN(lat) && !isNaN(lng)) {
                    const marker = new google.maps.Marker({
                        position: { lat: lat, lng: lng },
                        map: map,
                        label: (index + 1).toString(),
                        animation: google.maps.Animation.DROP
                    });

                    markers.push(marker);
                    bounds.extend(marker.getPosition());

                    const item = document.createElement('div');
                    item.className = "list-group-item bg-transparent px-0 border-0 mb-2";

                    item.innerHTML = `
                        <div class="d-flex align-items-start mb-3">
                            <span class="badge bg-primary me-2">${index + 1}</span>
                            <div class="flex-grow-1">
                                <strong class="d-block" style="font-size: 0.9rem;">${escapeHtml(punto.nome || '')}</strong>
                                <p class="small text-muted m-0" style="line-height:1.2;">${escapeHtml(punto.descrizione || '')}</p>
                                <a href="https://www.google.com/maps/dir/?api=1&destination=${lat},${lng}"
                                   target="_blank"
                                   rel="noopener noreferrer"
                                   class="text-decoration-none small d-flex align-items-center mt-1">
                                    <i class="material-icons" style="font-size:12px;">directions</i>&nbsp;Naviga
                                </a>
                            </div>
                        </div>
                    `;

                    listBox.appendChild(item);
                }
            });

            if (markers.length > 0) {
                panel.classList.remove('d-none');
                map.fitBounds(bounds);
            } else {
                throw new Error("Nessuna coordinata valida restituita");
            }
        } else {
            throw new Error("Formato dati non valido");
        }

    } catch (error) {
        console.error("Errore:", error);
        alert("Si è verificato un problema con la risposta dell'AI. Riprova.");
    } finally {
        btn.disabled = false;
        btn.innerHTML = `
            <span class="d-flex align-items-center justify-content-center">
                <i class="material-icons me-2">auto_awesome</i> Pianifica con l'AI
            </span>
        `;
    }
}

window.onload = initMap;
</script>
</body>
</html>