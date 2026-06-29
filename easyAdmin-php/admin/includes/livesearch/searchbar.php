<div class="card bg-light border-0">
    <div class="card-body p-4">
        <form action="<?php echo $formaction ?>" method="POST" id="mainSearchForm">
            <input type="hidden" name="action" value="insert-articolo">
            <input type="hidden" name="prodid" id="prodidSearch">
            <input type="hidden" name="prodqta" id="prodidSearch" value="1">
            <input type="hidden" name="operazioneid" id="operazioneid" value="<?php echo $operazioneId ?>">

            <div class="d-flex align-items-center mb-3 gap-3">
                <h5 class="text-secondary text-uppercase fw-bold mb-0">
                    <i class="bi bi-search pe-2"></i>Ricerca articolo
                </h5>
                <?php if ($inserimentoAutomatico == 0) { ?>
                    <button class="btn btn-outline-secondary btn-sm border-0 shadow-none" type="button"
                        data-bs-toggle="collapse" data-bs-target="#extraFilters" aria-expanded="false">
                        <i class="bi bi-sliders me-1"></i> Filtri avanzati
                    </button>
                <?php } ?>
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
                    <label for="inputScan" class="form-label small fw-bold text-primary"><i class="bi bi-upc-scan me-2"></i>EAN / Barcode</label>
                    <input type="text" class="form-control py-2 border-primary fw-bold" name="prodean" id="inputScan"
                        placeholder="Scansiona..." onkeyup="livesearch('ean')" autofocus autocomplete="off" />
                </div>

                <!--                 <div class="col-auto">
                    <label for="quantitaSearch" class="form-label small fw-bold text-secondary">Quantità</label>
                    <input type="number" class="form-control py-2 text-center fw-bold" name="prodqta" id="quantitaSearch"
                        value="1" min="1" style="width: 90px;" />
                </div> -->
                <?php if ($inserimentoAutomatico == 0) { ?>
                    <div class="col-auto d-flex gap-2">
                        <button type="submit" class="btn btn-primary px-3 py-2 shadow-sm">
                            <i class="bi bi-plus-circle me-2"></i>Aggiungi
                        </button>
                        <button type="button" onclick="location.reload()" class="btn btn-warning text-dark border shadow-sm py-2">
                            <i class="bi bi-arrow-counterclockwise"></i>
                        </button>
                    </div>
                <?php } ?>
            </div>
        </form>



        <form action="<?php echo $formaction ?>" method="POST" id="formInsAutomatico" class="mt-3">
            <input type="hidden" value="check-ins-automatico" name="action">
            <input type="hidden" name="operazioneid" id="operazioneid" value="<?php echo $operazioneId ?>">

            <div class="form-check form-switch d-flex align-items-center">
                <input class="form-check-input mt-0" type="checkbox" role="switch"
                    id="inserimentoAutomatico" name="inserimentoAutomatico"
                    value="<?php echo $inserimentoAutomatico ?>"
                    onchange="this.form.submit();"
                    <?php echo $inserimentoAutomatico == 1 ? 'checked' : '' ?>
                    style="cursor: pointer;">

                <label class="form-check-label ms-3 small" for="inserimentoAutomatico" style="cursor: pointer;">
                    <strong>Inserimento automatico</strong> (al cambio di questa opzione il campo di ricerca verrà svuotato)
                </label>
            </div>
            <!-- <div class="form-check">
                <input class="form-check-input" type="checkbox" value="<?php echo $inserimentoAutomatico ?>" id="inserimentoAutomatico" name="inserimentoAutomatico" onchange="return this.form.submit();" <?php echo $inserimentoAutomatico == 1 ? 'checked' : '' ?>>
                <label class="form-check-label" for="checkChecked">
                    <strong>Inserimento automatico al riempimento del campo</strong> (al cambio di questa opzione il campo di ricerca verrà svuotato)
                </label>
            </div> -->
        </form>
        <div id="alert-search" class="alert alert-warning mt-3 mb-0 py-2 border-0 shadow-sm" role="alert" style="display: none;">
            <i class="bi bi-exclamation-triangle pe-2"></i>Nessun risultato trovato.
        </div>

        <div class="list-group mt-2 border-0 shadow-sm" id="resList"
            style="max-height: 300px; overflow-y: auto;">
        </div>
    </div>
</div>
