<?php

use App\Core\Http\Csrf;

$roles = $rolesPermService->getRoles();

?>

<div class="d-flex justify-content-end align-items-center mb-4">
    <button type="button"
        class="btn btn-primary rounded-0 px-4 py-2 d-flex align-items-center shadow-sm"
        data-bs-toggle="modal"
        data-bs-target="#createRoleModal"
        onclick="prepareCreateModal()">
        <i class="bi bi-person-plus fs-5 me-2"></i> 
        <span class="fw-bold text-uppercase" style="font-size: 0.85rem; letter-spacing: 0.5px;">Nuovo Ruolo</span>
    </button>
</div>

<div class="table-responsive table-permissions-container">
    <table class="table table-hover align-middle table-permissions m-0 rounded-0">
        <thead class="table-dark">
            <tr>
                <th class="ps-3 py-3 rounded-0 border-0 text-start">Ruolo</th>
                <th class="py-3 rounded-0 border-0 text-center">Peso (Priorità)</th>
                <th class="pe-3 py-3 rounded-0 border-0 text-end">Azioni</th>
            </tr>
        </thead>
        <tbody>
            <?php foreach ($roles as $role): ?>
                <tr>
                    <td class="col-role ps-3 border-end">
                        <div class="d-flex align-items-center">
                            <i class="bi bi-shield-shaded text-primary me-2"></i>
                            <?php echo htmlspecialchars($role['name']); ?>
                        </div>
                    </td>

                    <td class="text-center">
                        <span class="badge bg-light text-dark border fw-medium px-3 py-2 rounded-0">
                            <?php echo htmlspecialchars($role['weight']); ?>
                        </span>
                    </td>

                    <td class="pe-3 text-end">
                        <div class="d-inline-flex gap-2">
                            <button type="button"
                                class="btn btn-outline-primary border-0 rounded-0 p-2"
                                data-bs-toggle="modal"
                                data-bs-target="#editRoleModal"
                                onclick="prepareEditModal('<?= $role['id'] ?>', '<?= htmlspecialchars($role['name'], ENT_QUOTES) ?>', <?= $role['weight'] ?>)"
                                title="Modifica Ruolo">
                                <i class="bi bi-pencil-square fs-5"></i>
                            </button>

                            <button type="button"
                                class="btn btn-outline-danger border-0 rounded-0 p-2"
                                data-bs-toggle="modal"
                                data-bs-target="#deleteRoleModal"
                                onclick="prepareDeleteModal('<?= $role['id'] ?>', '<?= htmlspecialchars($role['name'], ENT_QUOTES) ?>')"
                                title="Elimina Ruolo">
                                <i class="bi bi-trash3 fs-5"></i>
                            </button>
                        </div>
                    </td>
                </tr>
            <?php endforeach; ?>
        </tbody>
    </table>
</div>

<div class="modal fade" id="createRoleModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog shadow">
        <form method="POST" action="<?php echo $urlGestioneRbac . '/save.php' ?>" class="modal-content">
            <input type="hidden" name="csrf" value="<?php echo htmlspecialchars(Csrf::csrf_token()) ?>">
            <input type="hidden" name="action" value="create_role">

            <div class="modal-header">
                <h5 class="modal-title">Crea Nuovo Ruolo</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <div class="mb-3">
                    <label class="form-label fw-bold">Nome Ruolo</label>
                    <input type="text" name="role_name" id="create-role-name" class="form-control" required>
                </div>
                <div class="mb-3">
                    <label class="form-label fw-bold">Peso Ruolo</label>
                    <input type="number" name="role_weight" id="create-role-weight" class="form-control" required>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-light" data-bs-dismiss="modal">Annulla</button>
                <button type="submit" class="btn btn-primary">Crea Ruolo</button>
            </div>
        </form>
    </div>
</div>


<div class="modal fade" id="editRoleModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog shadow">
        <form method="POST" action="<?php echo $appUrl . '/save.php' ?>" class="modal-content">
            <input type="hidden" name="csrf" value="<?php echo htmlspecialchars(Csrf::csrf_token()) ?>">
            <input type="hidden" name="action" value="update_role">

            <div class="modal-header">
                <h5 class="modal-title">Modifica Ruolo</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <input type="hidden" name="role_id" id="edit-role-id">
                <div class="mb-3">
                    <label class="form-label fw-bold">Nome Ruolo</label>
                    <input type="text" name="new_role_name" id="edit-role-name" class="form-control" required>
                </div>
                <div class="mb-3">
                    <label class="form-label fw-bold">Peso Ruolo</label>
                    <input type="number" name="new_role_weight" id="edit-role-weight" class="form-control" required>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-light" data-bs-dismiss="modal">Annulla</button>
                <button type="submit" class="btn btn-primary">Salva Modifiche</button>
            </div>
        </form>
    </div>
</div>

<div class="modal fade" id="deleteRoleModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog">
        <form method="POST" action="<?php echo $urlGestioneRbac . '/save.php' ?>" class="modal-content">
            <input type="hidden" name="csrf" value="<?php echo htmlspecialchars(Csrf::csrf_token()) ?>">
            <input type="hidden" name="action" value="delete_role">

            <div class="modal-header bg-danger text-white">
                <h5 class="modal-title">Conferma Eliminazione</h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body text-center">
                <p>Sei sicuro di voler eliminare il ruolo <strong id="delete-role-name-display"></strong>?</p>
                <input type="hidden" name="role_id" id="delete-role-id">
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-light" data-bs-dismiss="modal">Annulla</button>
                <button type="submit" class="btn btn-danger">Elimina</button>
            </div>
        </form>
    </div>
</div>

<script>
    function prepareCreateModal() {
        document.getElementById('create-role-id').value = '';
        document.getElementById('create-role-name').value = '';
    }

    function prepareEditModal(id, name, weight) {
        document.getElementById('edit-role-id').value = id;
        document.getElementById('edit-role-name').value = name;
        document.getElementById('edit-role-weight').value = weight;
    }

    function prepareDeleteModal(id, name) {
        document.getElementById('delete-role-id').value = id;
        document.getElementById('delete-role-name-display').innerText = name;
    }
</script>