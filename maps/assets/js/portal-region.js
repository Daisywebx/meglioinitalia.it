(function () {
    'use strict';

    const App = {
        map: null,
        markers: [],
        config: window.PORTAL_REGION_CONFIG || {}
    };

    function byId(id) {
        return document.getElementById(id);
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

    function normalizeText(str) {
        return String(str || '')
            .normalize('NFD')
            .replace(/[\u0300-\u036f]/g, '')
            .toLowerCase()
            .trim();
    }

    function escapeRegExp(str) {
        return String(str).replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    }

    function showPromptError(msg) {
        const box = byId('prompt-error');
        if (!box) return;
        box.textContent = msg;
        box.classList.remove('d-none');
    }

    function hidePromptError() {
        const box = byId('prompt-error');
        if (!box) return;
        box.textContent = '';
        box.classList.add('d-none');
    }

    function fillPrompt(text) {
        const input = byId('ai-input');
        if (!input) return;
        input.value = text || '';
        hidePromptError();
        input.focus();
    }

    function bindSuggestionChips() {
        document.addEventListener('click', function (event) {
            const chip = event.target.closest('.suggestion-chip[data-prompt]');
            if (!chip) return;

            const prompt = chip.getAttribute('data-prompt') || '';
            const input = byId('ai-input');

            if (input && prompt) {
                input.value = prompt;
                hidePromptError();
                input.focus();
            }
        });
    }

    function clearMarkers() {
        App.markers.forEach(function (m) {
            m.setMap(null);
        });
        App.markers = [];
    }

    function promptContainsOtherRegions(prompt) {
        const normPrompt = normalizeText(prompt);
        const currentRegion = normalizeText(App.config.regione || '');
        const names = (App.config.regioniNomi || []).map(normalizeText);

        const presenti = names.filter(function (regionName) {
            return regionName && normPrompt.includes(regionName);
        });

        return presenti.filter(function (regionName) {
            return regionName !== currentRegion;
        });
    }

    function findPromptTargetRegion(prompt) {
        const normPrompt = normalizeText(prompt);
        const currentSlug = String(App.config.regionSlug || '');
        const localitaRegioni = App.config.localitaRegioni || {};
        const regioniLabels = App.config.regioniLabels || {};
        const matches = [];

        Object.keys(localitaRegioni).forEach(function (placeName) {
            const normPlace = normalizeText(placeName);
            const targetSlug = String(localitaRegioni[placeName] || '');

            if (!normPlace || !targetSlug || targetSlug === currentSlug) return;

            const re = new RegExp('(^|[^a-z0-9])' + escapeRegExp(normPlace) + '([^a-z0-9]|$)', 'i');
            if (re.test(normPrompt)) {
                matches.push({
                    placeName: placeName,
                    targetSlug: targetSlug,
                    targetName: regioniLabels[targetSlug] || targetSlug,
                    len: normPlace.length
                });
            }
        });

        matches.sort(function (a, b) {
            return b.len - a.len;
        });

        return matches[0] || null;
    }

    function switchRegionForPrompt(prompt) {
        const target = findPromptTargetRegion(prompt);

        if (!target) return false;

        try {
            sessionStorage.setItem('mii_pending_prompt', prompt);
            sessionStorage.setItem('mii_pending_region_notice', 'Ricerca spostata su ' + target.targetName + ' per "' + target.placeName + '".');
            sessionStorage.setItem('mii_pending_autorun', '1');
        } catch (e) {
            // Se sessionStorage non e disponibile, il redirect resta comunque corretto.
        }

        const url = new URL(window.location.href);
        url.searchParams.set('r', target.targetSlug);
        window.location.href = url.toString();
        return true;
    }

    function restorePendingPrompt() {
        let prompt = '';
        let notice = '';
        let autorun = '';

        try {
            prompt = sessionStorage.getItem('mii_pending_prompt') || '';
            notice = sessionStorage.getItem('mii_pending_region_notice') || '';
            autorun = sessionStorage.getItem('mii_pending_autorun') || '';
            sessionStorage.removeItem('mii_pending_prompt');
            sessionStorage.removeItem('mii_pending_region_notice');
            sessionStorage.removeItem('mii_pending_autorun');
        } catch (e) {
            return;
        }

        if (prompt) {
            fillPrompt(prompt);
        }

        if (notice) {
            const help = byId('prompt-help');
            if (help) help.textContent = notice;
        }

        if (prompt && autorun === '1') {
            runSearchWhenMapReady(0);
        }
    }

    function runSearchWhenMapReady(attempt) {
        if (App.map) {
            handleSearch();
            return;
        }

        if (attempt >= 30) return;

        setTimeout(function () {
            runSearchWhenMapReady(attempt + 1);
        }, 150);
    }

    function validatePrompt(prompt) {
        const clean = String(prompt || '').trim();

        if (clean.length === 0) {
            return 'Inserisci una richiesta.';
        }

        if (clean.length < 8) {
            return 'La richiesta è troppo breve. Descrivi meglio il viaggio che desideri.';
        }

        if (clean.length > 800) {
            return 'La richiesta è troppo lunga. Riducila a massimo 800 caratteri.';
        }

        if (/https?:\/\//i.test(clean)) {
            return 'Non inserire link nella richiesta.';
        }

        if (/[<>]/.test(clean)) {
            return 'La richiesta contiene caratteri non ammessi.';
        }

        const altreRegioni = promptContainsOtherRegions(clean);
        if (altreRegioni.length > 0) {
            return 'La richiesta deve riferirsi solo alla regione corrente: ' + App.config.regione + '.';
        }

        return null;
    }

    function sendEmail() {
        const intro = byId('itinerary-intro')?.innerText || '';
        const items = document.querySelectorAll('#itinerary-list .list-group-item strong');

        let bodyText = "Ecco l'itinerario creato su MeglioInItalia:\n\n" + intro + "\n\nTAPPE:\n";

        items.forEach(function (item, index) {
            bodyText += (index + 1) + '. ' + item.innerText + "\n";
        });

        const subject = encodeURIComponent('Il mio viaggio in ' + (App.config.regione || ''));
        window.location.href = 'mailto:?subject=' + subject + '&body=' + encodeURIComponent(bodyText);
    }

    function saveTrip() {
        const itineraryData = {
            regione: App.config.regione || '',
            descrizione: byId('itinerary-intro')?.innerText || '',
            data: new Date().toLocaleDateString('it-IT')
        };

        localStorage.setItem('ultimo_itinerario', JSON.stringify(itineraryData));

        const status = byId('save-status');
        if (!status) return;

        status.classList.remove('d-none');
        setTimeout(function () {
            status.classList.add('d-none');
        }, 3000);
    }

    function closePanel() {
        byId('itinerary-panel')?.classList.add('d-none');
    }

    function renderItinerary(data) {
        const panel = byId('itinerary-panel');
        const introBox = byId('itinerary-intro');
        const listBox = byId('itinerary-list');

        if (!panel || !introBox || !listBox || !App.map) {
            throw new Error('Componenti itinerario non disponibili');
        }

        clearMarkers();

        const bounds = new google.maps.LatLngBounds();
        introBox.innerText = data.descrizione_generale || '';
        listBox.innerHTML = '';

        data.itinerario.forEach(function (punto, index) {
            const lat = parseFloat(punto.lat);
            const lng = parseFloat(punto.lng);

            if (!isNaN(lat) && !isNaN(lng)) {
                const marker = new google.maps.Marker({
                    position: { lat: lat, lng: lng },
                    map: App.map,
                    label: String(index + 1),
                    animation: google.maps.Animation.DROP
                });

                App.markers.push(marker);
                bounds.extend(marker.getPosition());

                const item = document.createElement('div');
                item.className = 'list-group-item bg-transparent px-0 border-0 mb-2';
                item.innerHTML =
                    '<div class="d-flex align-items-start mb-3">' +
                    '<span class="badge bg-primary me-2">' + (index + 1) + '</span>' +
                    '<div class="flex-grow-1">' +
                    '<strong class="d-block" style="font-size: 0.9rem;">' + escapeHtml(punto.nome || '') + '</strong>' +
                    '<p class="small text-muted m-0" style="line-height:1.2;">' + escapeHtml(punto.descrizione || '') + '</p>' +
                    '<a href="https://www.google.com/maps/dir/?api=1&destination=' + lat + ',' + lng + '"' +
                    ' target="_blank" rel="noopener noreferrer"' +
                    ' class="text-decoration-none small d-flex align-items-center mt-1">' +
                    '<span class="material-symbols-outlined" style="font-size:12px;">directions</span>&nbsp;Naviga' +
                    '</a>' +
                    '</div>' +
                    '</div>';

                listBox.appendChild(item);
            }
        });

        if (App.markers.length === 0) {
            throw new Error('Nessuna coordinata valida restituita');
        }

        panel.classList.remove('d-none');
        App.map.fitBounds(bounds);
    }

    async function handleSearch() {
        const input = byId('ai-input');
        const btn = byId('btn-ai-search');

        if (!input || !btn) return;

        const prompt = input.value.trim();
        const promptError = validatePrompt(prompt);

        if (promptError) {
            showPromptError(promptError);
            input.focus();
            return;
        }

        if (switchRegionForPrompt(prompt)) {
            return;
        }

        hidePromptError();

        btn.disabled = true;
        btn.innerHTML = '<span class="spinner-border spinner-border-sm me-2"></span> Analisi...';

        try {
            const response = await fetch(App.config.apiUrl || 'api-mappa.php', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                    'X-CSRF-Token': App.config.csrfToken || ''
                },
                body: JSON.stringify({
                    prompt: prompt,
                    regione: App.config.regione || ''
                })
            });

            const data = await response.json();

            if (!response.ok) {
                throw new Error(data.error || 'Errore API');
            }

            if (!data || !Array.isArray(data.itinerario)) {
                throw new Error('Formato dati non valido');
            }

            renderItinerary(data);
        } catch (error) {
            console.error('Errore:', error);
            alert("Si è verificato un problema con la risposta dell'AI. Riprova.");
        } finally {
            btn.disabled = false;
            btn.innerHTML =
                '<span class="d-flex align-items-center justify-content-center">' +
                '<i class="material-icons me-2">auto_awesome</i> Pianifica con l\'AI' +
                '</span>';
        }
    }

    function initMap() {
        if (!window.google || !google.maps || !byId('map')) return;

        App.map = new google.maps.Map(byId('map'), {
            zoom: App.config.zoom || 9,
            center: App.config.center || { lat: 43.7711, lng: 11.2486 },
            mapTypeId: 'terrain',
            disableDefaultUI: true,
            zoomControl: true,
            zoomControlOptions: {
                position: google.maps.ControlPosition.LEFT_CENTER
            }
        });
    }

    function bindRegionSwitcher() {
        const select = byId('region-switcher');
        if (!select) return;

        select.addEventListener('change', function () {
            const slug = select.value || '';
            if (!slug) return;

            const url = new URL(window.location.href);
            url.searchParams.set('r', slug);
            window.location.href = url.toString();
        });
    }

    function bindUi() {
        bindSuggestionChips();
        bindRegionSwitcher();
        byId('btn-ai-search')?.addEventListener('click', handleSearch);
        byId('btn-email-trip')?.addEventListener('click', sendEmail);
        byId('btn-save-trip')?.addEventListener('click', saveTrip);
        byId('btn-close-panel')?.addEventListener('click', closePanel);
    }

    window.initMap = initMap;

    window.MeglioInItaliaRegion = {
        fillPrompt,
        validatePrompt,
        handleSearch,
        initMap,
        sendEmail,
        saveTrip
    };

    window.addEventListener('DOMContentLoaded', function () {
        bindUi();
        restorePendingPrompt();
    });
})();
