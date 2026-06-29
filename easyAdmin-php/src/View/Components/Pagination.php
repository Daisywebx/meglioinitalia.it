<?php

/* 

Esempio di utilizzo:

$perPage = 100;

$pagination = new Pagination(
    count($allLogs),
    $perPage,
    Request::get('p', 1)
);

<?php if ($totalPages > 1): ?>
    <div class="pagination">
        <?php if (!$pagination->isFirst()): ?>
            <a href="<?= $pagination->prevUrl() ?>" class="pg-btn">« Indietro</a>
        <?php endif; ?>

        <span class="pg-btn active">Pagina <?= $page ?> di <?= $totalPages ?></span>

        <?php if (!$pagination->isLast()): ?>
            <a href="<?= $pagination->nextUrl() ?>" class="pg-btn">Avanti »</a>
        <?php endif; ?>
    </div>
<?php endif; ?>

*/

namespace App\View\Components;

use App\Core\View;

class Pagination
{
    private int $totalItems;
    private int $perPage;
    private int $currentPage;
    private int $totalPages; // Dichiarata correttamente
    private string $baseUrl;
    private string $paramName;

    public function __construct(int $totalItems, int $perPage = 100, $currentPage = 1, string $paramName = 'p')
    {
        $this->totalItems = $totalItems;
        $this->perPage = $perPage;
        $this->paramName = $paramName;

        // Calcolo del totale pagine
        $this->totalPages = (int)ceil($this->totalItems / $this->perPage);

        // Protezione range pagina (non inferiore a 1, non superiore al massimo)
        $this->currentPage = max(1, min((int)$currentPage, $this->totalPages ?: 1));

        // Genera la base URL mantenendo gli altri parametri GET (cat, date_from, ecc.)
        $params = $_GET;
        unset($params[$this->paramName]); // Rimuoviamo la pagina corrente per rigenerarla pulita
        $this->baseUrl = http_build_query($params);
    }


    /**
     * Calcola i numeri di pagina da mostrare (max 10 elementi inclusi i puntini)
     */
    public function getPageRange(): array
    {
        $pages = [];
        $total = $this->totalPages;
        $current = $this->currentPage;
        $maxVisible = 10;

        if ($total <= $maxVisible) {
            // Se le pagine sono poche, le mostriamo tutte
            for ($i = 1; $i <= $total; $i++) {
                $pages[] = $i;
            }
        } else {
            // Logica con i puntini: mostriamo sempre 1, l'ultima, e un range intorno alla corrente
            $pages[] = 1;

            $start = max(2, $current - 2);
            $end = min($total - 1, $current + 2);

            if ($start > 2) {
                $pages[] = '...';
            }

            for ($i = $start; $i <= $end; $i++) {
                $pages[] = $i;
            }

            if ($end < $total - 1) {
                $pages[] = '...';
            }

            $pages[] = $total;
        }

        return $pages;
    }

    public function getCurrentPage(): int
    {
        return $this->currentPage;
    }

    public function getTotalPages(): int
    {
        return $this->totalPages;
    }

    public function isFirst(): bool
    {
        return $this->currentPage <= 1;
    }

    public function isLast(): bool
    {
        return $this->currentPage >= $this->totalPages;
    }

    /**
     * Genera l'URL per la prima pagina
     */
    public function firstUrl(): string
    {
        return $this->url(1);
    }

    /**
     * Genera l'URL per l'ultima pagina
     */
    public function lastUrl(): string
    {
        return $this->url($this->totalPages);
    }

    /**
     * Genera l'URL per una specifica pagina
     */
    public function url(int $page): string
    {
        $query = $this->baseUrl;
        if (!empty($query)) {
            $query .= "&" . $this->paramName . "=" . $page;
        } else {
            $query = $this->paramName . "=" . $page;
        }
        return "?" . $query;
    }

    public function prevUrl(): ?string
    {
        return !$this->isFirst() ? $this->url($this->currentPage - 1) : null;
    }

    public function nextUrl(): ?string
    {
        return !$this->isLast() ? $this->url($this->currentPage + 1) : null;
    }

    public function display()
    {
        if ($this->getTotalPages() > 1) {
            View::component('/pagination', $this);
        }

        return ''; // Ritorna stringa vuota se non c'è paginazione
    }
}
