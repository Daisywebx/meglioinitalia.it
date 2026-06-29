/**
 * Alert Auto-Dismiss
 * - Animazione fade-out prima della rimozione dal DOM
 * - Progress bar visiva del countdown
 * - Pausa su hover
 * - Chiusura manuale al click
 */
(function () {
    const alertElement = document.getElementById('alertMessage');
    if (!alertElement) return;

    const TIMEOUT = 5000; // ms
    let elapsed = 0;
    let interval = null;
    let timeout = null;

    /* ── Progress bar ─────────────────────────────────────────────── */
    const bar = document.createElement('div');
    bar.style.cssText = `
        position: absolute;
        bottom: 0; left: 0;
        height: 3px;
        width: 100%;
        background: currentColor;
        opacity: .35;
        border-radius: 0 0 10px 10px;
        transform-origin: left;
        transition: transform ${TIMEOUT}ms linear;
    `;
    alertElement.appendChild(bar);

    // Avvia la riduzione della barra (requestAnimationFrame garantisce
    // che la transizione CSS parta dopo il primo render)
    requestAnimationFrame(() => {
        requestAnimationFrame(() => {
            bar.style.transform = 'scaleX(0)';
        });
    });

    /* ── Funzioni start / pause ───────────────────────────────────── */
    function start() {
        const remaining = TIMEOUT - elapsed;

        // Riprende la transizione dalla posizione corrente
        const progress = 1 - elapsed / TIMEOUT;
        bar.style.transition = `transform ${remaining}ms linear`;
        bar.style.transform = 'scaleX(0)';
        // Forza il reflow per applicare la transizione residua
        bar.offsetWidth; // eslint-disable-line no-unused-expressions

        timeout = setTimeout(dismiss, remaining);

        // Aggiorna elapsed ogni 100ms per sapere dove siamo al pause
        interval = setInterval(() => { elapsed += 100; }, 100);
    }

    function pause() {
        clearTimeout(timeout);
        clearInterval(interval);

        // Congela la barra nella posizione attuale
        const progress = 1 - elapsed / TIMEOUT;
        bar.style.transition = 'none';
        bar.style.transform = `scaleX(${progress})`;
    }

    /* ── Dismiss con animazione ───────────────────────────────────── */
    function dismiss() {
        clearTimeout(timeout);
        clearInterval(interval);

        alertElement.classList.add('alert-dismissing');

        // Rimuove dal DOM dopo che l'animazione CSS è finita
        alertElement.addEventListener('animationend', () => {
            alertElement.remove();
        }, { once: true });
    }

    /* ── Event listeners ──────────────────────────────────────────── */
    alertElement.addEventListener('mouseenter', pause);
    alertElement.addEventListener('mouseleave', start);
    alertElement.addEventListener('click', dismiss);

    // Avvio
    start();
})();