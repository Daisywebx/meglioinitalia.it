<div class="card bg-light border-0">
    <div class="card-body p-4">

        <div class="d-flex align-items-center mb-3 gap-3">
            <h5 class="text-secondary text-uppercase fw-bold mb-0">
                <i class="bi bi-search pe-2"></i>Ricerca articolo
            </h5>
            <button class="btn btn-outline-secondary btn-sm border-0 shadow-none" type="button"
                data-bs-toggle="collapse" data-bs-target="#extraFilters" aria-expanded="false">
                <i class="bi bi-sliders me-1"></i> Filtri avanzati
            </button>
        </div>

        <div class="row g-2 align-items-end">
            <div class="col-12 collapse mb-2" id="extraFilters">
                <div class="row g-2 p-3 border rounded bg-white shadow-sm">
                    <div class="col">
                        <label for="codSearch" class="form-label small fw-bold text-secondary">Codice</label>
                        <input type="text" class="form-control py-2" name="prodcod" id="codSearch"
                            placeholder="Codice..." onkeyup="livesearch('cod')" autocomplete="off" />
                    </div>

                    <div class="col">
                        <label for="descrSearch" class="form-label small fw-bold text-secondary">Descrizione</label>
                        <input type="text" class="form-control py-2" name="prodnome" id="descrSearch"
                            placeholder="Descrizione..." onkeyup="livesearch('descr')" autocomplete="off" />
                    </div>
                </div>
            </div>

            <div class="col">
                <label for="eanSearch" class="form-label small fw-bold text-primary"><i class="bi bi-upc-scan me-2"></i>EAN / Barcode</label>
                <input type="text" class="form-control py-2 border-primary fw-bold" name="prodean" id="eanSearch"
                    placeholder="Scansiona..." onkeyup="livesearch('ean')" autofocus autocomplete="off" />
            </div>

            <div class="col-auto d-flex gap-2">
                <a href="/easyAdmin-php/admin/magazzino/gestione-giacenze" class="btn btn-warning text-dark border shadow-sm py-2">
                    <i class="bi bi-arrow-counterclockwise"></i>
                </a>
            </div>
        </div>

        <div id="alert-search" class="alert alert-warning mt-3 mb-0 py-2 border-0 shadow-sm" role="alert" style="display: none;">
            <i class="bi bi-exclamation-triangle pe-2"></i>Nessun risultato trovato.
        </div>

        <div class="list-group mt-2 border-0 shadow-sm" id="resList"
            style="max-height: 300px; overflow-y: auto;">
        </div>
    </div>
</div>