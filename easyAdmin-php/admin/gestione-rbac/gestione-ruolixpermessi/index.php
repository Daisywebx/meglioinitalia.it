<?php

use App\Core\Http\Csrf;

$permissions = $rolesPermService->getPermissions();
$roles = $rolesPermService->getRoles();
$rolexPermissions = $rolesPermService->getRolexPermissions();

?>

<form method="POST" action="<?php echo $urlGestioneRbac . '/save.php' ?>">
    <input type="hidden" name="csrf" value="<?php echo htmlspecialchars(Csrf::csrf_token()) ?>">
    <input type="hidden" name="action" value="update_roles_permissions">

    <div class="table-responsive table-permissions-container">
        <table class="table table-hover align-middle table-permissions m-0 rounded-0">
            <thead class="table-dark">
                <tr>
                    <th class="ps-3 py-3 rounded-0 border-0">Ruolo</th>
                    <?php
                    foreach ($rolesPermService->permissionTypes as $type):
                        if (!empty($permissions[$type])):
                    ?>
                            <th class="py-3 text-center rounded-0 border-0 border-start border-secondary">
                                <span class="d-block text-uppercase opacity-50 mb-1" style="font-size: 0.7rem; letter-spacing: 1px;">PERMESSI DI</span>
                                <?php echo ucfirst($rolesPermService->nomiTabella[$type]); ?>
                            </th>
                    <?php
                        endif;
                    endforeach;
                    ?>
                </tr>
            </thead>
            <tbody>
                <?php foreach ($roles as $role): ?>
                    <tr>
                        <td class="col-role ps-3 border-end">
                            <div class="d-flex align-items-center">
                                <i class="bi bi-shield-lock text-primary me-2"></i>
                                <?php echo htmlspecialchars($role['name']); ?>
                            </div>
                        </td>

                        <?php
                        foreach ($rolesPermService->permissionTypes as $type):
                            if (!empty($permissions[$type])):
                        ?>
                                <td class="p-0 border-end">
                                    <div class="d-flex flex-column py-2 ps-3 pe-0">
                                        <?php foreach ($permissions[$type] as $perm): ?>
                                            <div class="form-check d-flex align-items-center permesso-item mb-0">
                                                <input class="form-check-input rounded-0" type="checkbox"
                                                    name="role_permissions[<?php echo $role['id'] ?>][<?php echo $perm['id'] ?>]"
                                                    id="role_<?php echo $role['id'] ?>_perm_<?php echo $perm['id'] ?>"
                                                    <?php echo $rolesPermService->roleHasPermission($role['id'], $perm['id']) ? 'checked' : '' ?>
                                                    <?php echo $user->can('edit_permessi') ? '' : 'disabled' ?>>

                                                <label class="form-check-label fw-medium" for="role_<?php echo $role['id'] ?>_perm_<?php echo $perm['id'] ?>">
                                                    <?php echo htmlspecialchars($perm['label']); ?>
                                                </label>

                                                <i class="bi bi-info-circle text-muted ms-auto opacity-50"
                                                    data-bs-toggle="tooltip"
                                                    title="<?php echo htmlspecialchars($perm['description']); ?>"
                                                    style="font-size: 0.9rem; cursor: help;">
                                                </i>
                                            </div>
                                        <?php endforeach; ?>
                                    </div>
                                </td>
                        <?php
                            endif;
                        endforeach;
                        ?>
                    </tr>
                <?php endforeach; ?>
            </tbody>
        </table>
    </div>
    <?php
    if ($user->can('edit_permessi')):
    ?>
        <div class="mt-4 text-end">
            <button type="submit" class="btn btn-primary rounded-0 px-4 py-2 shadow-sm border-0">
                <i class="bi bi-save me-2 fs-5"></i>
                <span class="fw-bold text-uppercase" style="font-size: 0.85rem; letter-spacing: 0.5px;">
                    Salva Modifiche
                </span>
            </button>
        </div>
    <?php
    endif;
    ?>
</form>