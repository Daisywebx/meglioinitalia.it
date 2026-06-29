<?php

require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/bootstrap.php';
require_once $_SERVER["DOCUMENT_ROOT"] . '/easyAdmin-php/admin/gestione-rbac/config.php';

use App\Core\Db\DatabaseManager;
use App\Core\Http\Request;
use App\Core\Http\Csrf;

use App\Repositories\User\UserRepo;
use App\Services\User\UserService;
use App\Services\User\AuthService;

use App\Repositories\User\RolePermRepo;
use App\Services\User\RolePermService;

use App\View\Components\FlashMessage;

$csrf_token = Request::post('csrf');
Csrf::assert_csrf($csrf_token);

$Db = DatabaseManager::getInstance();

$userRepo = new UserRepo($Db);

$userService = new UserService($Db, $userRepo);
$auth = new AuthService($userService);
$user = $auth->user();

$rolesPermRepo = new RolePermRepo($Db);
$rolesPermService = new RolePermService($Db, $rolesPermRepo);

if ($Cookie->get('tipo', 0) < 100) {
    if ($user->can('edit_permessi') === false) {
        echo "Non disponi dei permessi necessari per accedere a questa pagina.";
    }
}
$action = Request::post('action');

switch ($action) {

    case 'update_roles_permissions':
        $rolexPermissions = Request::post('role_permissions', []);

        if ($rolesPermService->updateRolexPermissions($rolexPermissions) === true) {
            FlashMessage::addFlashMessage('success', 'Ruoli e permessi aggiornati con successo.');
        } else {
            FlashMessage::addFlashMessage('danger', 'Si è verificato un errore durante l\'aggiornamento dei ruoli e permessi.');
        }

        break;

    case 'create_role':
        $role = Request::post('role_name');
        $weight = Request::post('role_weight');

        if ($rolesPermService->createRole($role, $weight) === true) {
            FlashMessage::addFlashMessage('success', 'Ruolo creato con successo.');
        } else {
            FlashMessage::addFlashMessage('danger', 'Si è verificato un errore durante la creazione del ruolo.');
        }

        break;

    case 'update_role':

        $roleId = Request::post('role_id');
        $newName = Request::post('new_role_name');
        $newWeight = Request::post('new_role_weight');

        if ($rolesPermService->updateRole($roleId, $newName, $newWeight) === true) {
            FlashMessage::addFlashMessage('success', 'Ruolo aggiornato con successo.');
        } else {
            FlashMessage::addFlashMessage('danger', 'Si è verificato un errore durante l\'aggiornamento del ruolo.');
        }

        break;

    case 'delete_role':
        $roleId = Request::post('role_id');

        if ($rolesPermService->deleteRole($roleId) === true) {
            FlashMessage::addFlashMessage('success', 'Ruolo eliminato con successo.');
        } else {
            FlashMessage::addFlashMessage('danger', 'Si è verificato un errore durante l\'eliminazione del ruolo.');
        }

        break;

    case 'create_permission':
        $permissionName = Request::post('permission_name');
        $permissionLabel = Request::post('permission_label');
        $permissionDescription = Request::post('permission_description');

        if ($rolesPermService->createPermission($permissionName, $permissionLabel, $permissionDescription) === true) {
            FlashMessage::addFlashMessage('success', 'Permesso creato con successo.');
        } else {
            FlashMessage::addFlashMessage('danger', 'Si è verificato un errore durante la creazione del permesso.');
        }

        break;

    case 'update_permission':
        $permissionId = Request::post('permission_id');
        $newName = Request::post('new_permission_name');
        $newLabel = Request::post('new_permission_label');
        $newDescription = Request::post('new_permission_description');

        if ($rolesPermService->updatePermission($permissionId, $newName, $newLabel, $newDescription) === true) {
            FlashMessage::addFlashMessage('success', 'Permesso aggiornato con successo.');
        } else {
            FlashMessage::addFlashMessage('danger', 'Si è verificato un errore durante l\'aggiornamento del permesso.');
        }

        break;

    case 'delete_permission':

        $permissionId = Request::post('permission_id');

        if ($rolesPermService->deletePermission($permissionId) === true) {
            FlashMessage::addFlashMessage('success', 'Permesso eliminato con successo.');
        } else {
            FlashMessage::addFlashMessage('danger', 'Si è verificato un errore durante l\'eliminazione del permesso.');
        }

        break;

    default:
        die("Azione non valida.");
}

header('Location: ' . $urlGestioneRbac);
