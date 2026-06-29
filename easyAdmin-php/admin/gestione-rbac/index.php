<?php

require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/bootstrap.php';
require_once $_SERVER["DOCUMENT_ROOT"] . '/easyAdmin-php/admin/gestione-rbac/config.php';
require_once PATH_SYS_FILE . "dashboard/dashboard_init.php";

use App\Core\Http\Request;
use App\Core\Db\DatabaseManager;
use App\Core\Http\Cookie;
use App\Repositories\User\UserRepo;
use App\Services\User\UserService;
use App\Services\User\AuthService;

use App\Repositories\User\RolePermRepo;
use App\Services\User\RolePermService;

use App\View\Components\FlashMessage;
use App\Core\Http\Csrf;

$breadCrumbs->add("Dashboard Admin", "/easyAdmin-php/admin/dashboard.php");
$breadCrumbs->add("Gestione RBAC", "/easyAdmin-php/admin/gestione-rbac");

$Db = DatabaseManager::getInstance();

$userRepo = new UserRepo($Db);
$userService = new UserService($Db, $userRepo);
$auth = new AuthService($userService);

$Cookie = Cookie::getInstance();

$auth->unsetUid(); // Da effettuare durante il logout
$auth->setUid($Cookie->get('ID')); // Da effettuare durante la login

$user = $auth->user();

// Classi per gestione ruoli e permessi, da utilizzare solamente all'interno del modulo di gestione ruoli-permessi
$rolesPermRepo = new RolePermRepo($Db);
$rolesPermService = new RolePermService($Db, $rolesPermRepo);

// Determina il tab corrente dall'URL, default è 'roles'
$currentTab = Request::get('tab', 'rolexpermissions');

// Mappa dei tab per sicurezza e controllo

$allowedTabs = [
    'rolexpermissions' => $dirGestioneRbac . '/gestione-ruolixpermessi/index.php',
    'roles' =>  $dirGestioneRbac . '/gestione-ruoli/index.php',
    'permissions' =>  $dirGestioneRbac . '/gestione-permessi/index.php'
];

// Se il tab nell'URL non è valido, torna al default
if (!array_key_exists($currentTab, $allowedTabs)) {
    $currentTab = 'rolexpermissions';
}

require_once  $pathTemplate . '/inc/AdmTplStart.php';
?>

<div class="container">
    <?php
    if ($Cookie->get('tipo', 0) < 100) {
        if ($user->can('read_permessi') === false) {
            echo "Non disponi dei permessi necessari per accedere a questa pagina.";
        }
    } else {
    ?>
        <h2>Role Based Access Control</h2>

        <?php FlashMessage::display(); ?>

        <div class="card shadow-sm border-0 rounded-0">
            <div class="card-header bg-light p-0 border-0 rounded-0">
                <ul class="nav nav-tabs border-0 flex-nowrap" style="margin-bottom: -1px;">

                    <li class="nav-item">
                        <a class="nav-link rounded-0 border-0 py-3 px-4 <?= $currentTab === 'rolexpermissions' ? 'text-primary bg-white fw-bold border-top border-primary' : 'text-muted' ?>"
                            style="<?= $currentTab === 'rolexpermissions' ? 'border-top-width: 4px !important; color: #0d6efd;' : '' ?> font-size: 0.8rem; letter-spacing: 0.8px;"
                            href="?tab=rolexpermissions">
                            <i class="bi bi-person-badge me-2"></i>
                            <span class="text-uppercase">Assegnazione</span>
                        </a>
                    </li>

                    <li class="nav-item">
                        <a class="nav-link rounded-0 border-0 py-3 px-4 <?= $currentTab === 'roles' ? 'active text-primary bg-white fw-bold border-top border-primary' : 'text-muted' ?>"
                            style="<?= $currentTab === 'roles' ? 'border-top-width: 4px !important; color: #0d6efd;' : '' ?> font-size: 0.8rem; letter-spacing: 0.8px;"
                            href="?tab=roles">
                            <i class="bi bi-shield-lock me-2"></i>
                            <span class="text-uppercase">Ruoli</span>
                        </a>
                    </li>

                    <li class="nav-item">
                        <a class="nav-link rounded-0 border-0 py-3 px-4 <?= $currentTab === 'permissions' ? 'active text-primary bg-white fw-bold border-top border-primary' : 'text-muted' ?>"
                            style="<?= $currentTab === 'permissions' ? 'border-top-width: 4px !important; color: #0d6efd;' : '' ?> font-size: 0.8rem; letter-spacing: 0.8px;"
                            href="?tab=permissions">
                            <i class="bi bi-gear me-2"></i>
                            <span class="text-uppercase">Permessi</span>
                        </a>
                    </li>

                </ul>
            </div>

            <div class="card-body p-4 bg-white rounded-0" style="border-top: 1px solid #dee2e6;">
                <div class="tab-content-area">
                    <?php require_once $allowedTabs[$currentTab]; ?>
                </div>
            </div>
        </div>
    <?php } ?>
</div>

<?php
require_once $pathTemplate . '/inc/AdmTplEnd-1.php';
?>

<script src="/easyAdmin-php/admin/includes/js/layout.js"></script>

<?php
require_once $pathTemplate . '/inc/AdmTplEnd-2.php';
