<?php

use App\Core\Http\Csrf;

$permessi = $rolesPermService->getPermissions();

?>

<div class="d-flex justify-content-end align-items-center mb-4">
    <button type="button"
        class="btn btn-primary rounded-0 px-4 py-2 d-flex align-items-center shadow-sm"
        data-bs-toggle="modal"
        data-bs-target="#createPermissionModal"
        onclick="prepareCreatePermissionModal()">
        <i class="bi bi-plus-lg fs-5 me-2"></i> 
        <span class="fw-bold text-uppercase" style="font-size: 0.85rem; letter-spacing: 0.5px;">Nuovo Permesso</span>
    </button>
</div>

<div class="table-responsive table-permissions-container border-0">
    <?php foreach ($permessi as $type => $permessiByType): ?>
        <table class="table table-hover align-middle table-permissions mb-4 shadow-sm rounded-0">
            <thead>
                <tr class="table-dark">
                    <th colspan="4" class="py-3 ps-3 rounded-0 border-0">
                        <span class="d-block text-uppercase opacity-50 mb-1" style="font-size: 0.65rem; letter-spacing: 1px;">Permessi di</span>
                        <i class="bi bi-folder2-open me-2 text-info"></i><?php echo ucfirst($rolesPermService->nomiTabella[$type]); ?>
                    </th>
                </tr>
                <tr class="table-secondary text-start fw-bold" style="font-size: 0.85rem;">
                    <th class="ps-3 border-0">Nome tecnico</th>
                    <th class="border-0">Etichetta</th>
                    <th class="border-0">Descrizione</th>
                    <th class="pe-3 text-end border-0">Azioni</th>
                </tr>
            </thead>
            <tbody>
                <?php foreach ($permessiByType as $permesso): ?>
                    <tr>
                        <td class="col-role ps-3 border-end" style="width: 25%;">
                            <code class="text-primary-emphasis bg-primary-subtle px-2 py-1 border border-primary-subtle fw-medium" style="font-size: 0.9rem;">
                                <?= htmlspecialchars($permesso['name']); ?>
                            </code>
                        </td>

                        <td style="width: 25%;" class="fw-bold text-dark">
                            <?= htmlspecialchars($permesso['label']); ?>
                        </td>

                        <td style="width: 30%;" class="text-muted small">
                            <?= htmlspecialchars($permesso['description']); ?>
                        </td>

                        <td style="width: 20%;" class="pe-3 text-end">
                            <div class="d-inline-flex gap-2">
                                <button type="button"
                                    class="btn btn-outline-primary border-0 rounded-0 p-2"
                                    data-bs-toggle="modal"
                                    data-bs-target="#editPermissionModal"
                                    data-bs-id="<?= htmlspecialchars($permesso['id']) ?>"
                                    data-bs-name="<?= htmlspecialchars($permesso['name'], ENT_QUOTES) ?>"
                                    data-bs-label="<?= htmlspecialchars($permesso['label'], ENT_QUOTES) ?>"
                                    data-bs-description="<?= htmlspecialchars($permesso['description'], ENT_QUOTES) ?>"
                                    title="Modifica">
                                    <i class="bi bi-pencil-square fs-5"></i>
                                </button>

                                <button type="button"
                                    class="btn btn-outline-danger border-0 rounded-0 p-2"
                                    data-bs-toggle="modal"
                                    data-bs-target="#deletePermissionModal"
                                    data-bs-id="<?= htmlspecialchars($permesso['id']) ?>"
                                    data-bs-name="<?= htmlspecialchars($permesso['name'], ENT_QUOTES) ?>"
                                    title="Elimina">
                                    <i class="bi bi-trash3 fs-5"></i>
                                </button>
                            </div>
                        </td>
                    </tr>
                <?php endforeach; ?>
            </tbody>
        </table>
    <?php endforeach; ?>
</div>

<div class="modal fade" id="createPermissionModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog shadow">
        <form method="POST" action="<?php echo $urlGestioneRbac . '/save.php' ?>" class="modal-content">
            <input type="hidden" name="csrf" value="<?php echo htmlspecialchars(Csrf::csrf_token()) ?>">
            <input type="hidden" name="action" value="create_permission">

            <div class="modal-header">
                <h5 class="modal-title">Crea Nuovo Permesso</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <div class="mb-2">
                    <label class="form-label fw-bold mb-1">Nome Tecnico</label>
                    <div class="d-flex align-items-center gap-2 mb-2">
                        <span class="text-muted small">Prefissi suggeriti:</span>
                        <div class="d-flex gap-1">
                            <button type="button" class="btn btn-outline-secondary btn-sm py-0 px-2 fw-bold" style="font-size: 0.8rem;" onclick="applyPrefix('create_', 'create-permission-name')">create_</button>
                            <button type="button" class="btn btn-outline-secondary btn-sm py-0 px-2 fw-bold" style="font-size: 0.8rem;" onclick="applyPrefix('read_', 'create-permission-name')">read_</button>
                            <button type="button" class="btn btn-outline-secondary btn-sm py-0 px-2 fw-bold" style="font-size: 0.8rem;" onclick="applyPrefix('edit_', 'create-permission-name')">edit_</button>
                            <button type="button" class="btn btn-outline-secondary btn-sm py-0 px-2 fw-bold" style="font-size: 0.8rem;" onclick="applyPrefix('delete_', 'create-permission-name')">delete_</button>
                        </div>
                    </div>
                    <input type="text" name="permission_name" id="create-permission-name"
                        class="form-control font-monospace"
                        placeholder="es. create_utenti" required>
                    <div class="form-text small">Usa solo lettere minuscole e underscore.</div>
                </div>

                <div class="mt-3 mb-3">
                    <label class="form-label fw-bold">Etichetta Permesso</label>
                    <input type="text" name="permission_label" id="create-permission-label" class="form-control" placeholder="es. Creazione Utenti" required>
                </div>

                <div class="mt-3 mb-2">
                    <label class="form-label fw-bold">Descrizione Permesso</label>
                    <textarea name="permission_description" id="create-permission-description" class="form-control" rows="2"></textarea>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-light" data-bs-dismiss="modal">Annulla</button>
                <button type="submit" class="btn btn-primary">Crea Permesso</button>
            </div>
        </form>
    </div>
</div>

<div class="modal fade" id="editPermissionModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog shadow">
        <form method="POST" action="<?php echo $urlGestioneRbac . '/save.php' ?>" class="modal-content">
            <input type="hidden" name="csrf" value="<?php echo htmlspecialchars(Csrf::csrf_token()) ?>">
            <input type="hidden" name="action" value="update_permission">

            <div class="modal-header">
                <h5 class="modal-title">Modifica Permesso</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <input type="hidden" name="permission_id" id="edit-permission-id">

                <div class="mb-2">
                    <label class="form-label fw-bold mb-1">Nome Tecnico</label>
                    <div class="d-flex align-items-center gap-2 mb-2">
                        <span class="text-muted small">Prefissi suggeriti:</span>
                        <div class="d-flex gap-1">
                            <button type="button" class="btn btn-outline-secondary btn-sm py-0 px-2 fw-bold" style="font-size: 0.8rem;" onclick="applyPrefix('create_', 'edit-permission-name')">create_</button>
                            <button type="button" class="btn btn-outline-secondary btn-sm py-0 px-2 fw-bold" style="font-size: 0.8rem;" onclick="applyPrefix('read_', 'edit-permission-name')">read_</button>
                            <button type="button" class="btn btn-outline-secondary btn-sm py-0 px-2 fw-bold" style="font-size: 0.8rem;" onclick="applyPrefix('edit_', 'edit-permission-name')">edit_</button>
                            <button type="button" class="btn btn-outline-secondary btn-sm py-0 px-2 fw-bold" style="font-size: 0.8rem;" onclick="applyPrefix('delete_', 'edit-permission-name')">delete_</button>
                        </div>
                    </div>
                    <input type="text" name="new_permission_name" id="edit-permission-name"
                        class="form-control font-monospace" required>
                    <div class="form-text small">Usa solo lettere minuscole e underscore.</div>
                </div>

                <div class="mt-3 mb-3">
                    <label class="form-label fw-bold">Etichetta Permesso</label>
                    <input type="text" name="new_permission_label" id="edit-permission-label" class="form-control" required>
                </div>

                <div class="mt-3 mb-2">
                    <label class="form-label fw-bold">Descrizione Permesso</label>
                    <textarea name="new_permission_description" id="edit-permission-description" class="form-control" rows="2"></textarea>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-light" data-bs-dismiss="modal">Annulla</button>
                <button type="submit" class="btn btn-primary px-4">Salva Modifiche</button>
            </div>
        </form>
    </div>
</div>

<div class="modal fade" id="deletePermissionModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog">
        <form method="POST" action="<?php echo $urlGestioneRbac . '/save.php' ?>" class="modal-content">
            <input type="hidden" name="csrf" value="<?php echo htmlspecialchars(Csrf::csrf_token()) ?>">
            <input type="hidden" name="action" value="delete_permission">

            <div class="modal-header bg-danger text-white">
                <h5 class="modal-title">Conferma Eliminazione</h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body text-center">
                <p>Sei sicuro di voler eliminare il permesso <strong id="delete-permission-name-display"></strong>?</p>
                <input type="hidden" name="permission_id" id="delete-permission-id">
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-light" data-bs-dismiss="modal">Annulla</button>
                <button type="submit" class="btn btn-danger">Elimina</button>
            </div>
        </form>
    </div>
</div>

<script>
    document.addEventListener('DOMContentLoaded', function() {

        // --- 1. PREPARE CREATE MODAL ---
        // Solitamente basta resettare il form all'apertura
        const createModal = document.getElementById('createPermissionModal'); // Verifica che l'ID coincida
        if (createModal) {
            createModal.addEventListener('show.bs.modal', function() {
                createModal.querySelector('#create-permission-id').value = '';
                createModal.querySelector('#create-permission-name').value = '';
                createModal.querySelector('#create-permission-label').value = '';
                createModal.querySelector('#create-permission-description').value = '';
            });
        }

        // --- 2. PREPARE EDIT MODAL ---
        const editModal = document.getElementById('editPermissionModal');
        if (editModal) {
            editModal.addEventListener('show.bs.modal', function(event) {
                // "relatedTarget" è il bottone che è stato cliccato
                const button = event.relatedTarget;

                // Estraiamo i valori dai data-bs attributes
                const id = button.getAttribute('data-bs-id');
                const name = button.getAttribute('data-bs-name');
                const label = button.getAttribute('data-bs-label');
                const description = button.getAttribute('data-bs-description');

                // Popoliamo i campi del modal
                editModal.querySelector('#edit-permission-id').value = id || '';
                editModal.querySelector('#edit-permission-name').value = name || '';
                editModal.querySelector('#edit-permission-label').value = label || '';
                editModal.querySelector('#edit-permission-description').value = description || '';
            });
        }

        // --- 3. PREPARE DELETE MODAL ---
        const deleteModal = document.getElementById('deletePermissionModal');
        if (deleteModal) {
            deleteModal.addEventListener('show.bs.modal', function(event) {
                const button = event.relatedTarget;

                const id = button.getAttribute('data-bs-id');
                const name = button.getAttribute('data-bs-name');

                deleteModal.querySelector('#delete-permission-id').value = id || '';
                const display = deleteModal.querySelector('#delete-permission-name-display');
                if (display) {
                    display.innerText = name || '';
                }
            });
        }
    });

    // Funzione per applicare il prefisso dai bottoni
    /**
     * Applica o sostituisce il prefisso tecnico
     * @param {string} prefix - Il prefisso da applicare (es. 'create_')
     * @param {string} targetId - L'ID dell'input da modificare
     */
    function applyPrefix(prefix, targetId) {
        const input = document.getElementById(targetId);
        if (!input) return;

        const currentValue = input.value;
        const prefixes = ['create_', 'read_', 'edit_', 'delete_'];

        // Cerchiamo se esiste già un prefisso
        let currentPrefix = prefixes.find(p => currentValue.startsWith(p));

        if (currentPrefix) {
            // Sostituiamo il vecchio prefisso mantenendo il resto del nome
            input.value = prefix + currentValue.slice(currentPrefix.length);
        } else {
            // Se non c'è prefisso o è un nome custom, lo aggiungiamo in testa
            input.value = prefix + currentValue;
        }

        input.focus();
    }

    // Applichiamo la formattazione automatica (minuscolo e underscore) a entrambi i campi
    ['create-permission-name', 'edit-permission-name'].forEach(id => {
        const el = document.getElementById(id);
        if (el) {
            el.addEventListener('input', function() {
                let start = this.selectionStart;
                let end = this.selectionEnd;

                // Sanitizzazione tecnica
                let val = this.value.toLowerCase();
                val = val.replace(/[^a-z0-9_]/g, '_');

                this.value = val;
                this.setSelectionRange(start, end);
            });
        }
    });

    // Auto-formattazione durante la digitazione
    document.getElementById('create-permission-name').addEventListener('input', function(e) {
        let start = this.selectionStart;
        let end = this.selectionEnd;

        // Trasforma in minuscolo e sostituisce spazi/caratteri speciali con underscore
        let val = this.value.toLowerCase();
        val = val.replace(/[^a-z0-9_]/g, '_');

        this.value = val;
        this.setSelectionRange(start, end); // Mantiene la posizione del cursore
    });
</script>