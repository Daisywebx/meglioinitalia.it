<?php

namespace App\Services\User;

use App\Core\Db\DbPdo;
use App\Repositories\User\RolePermRepo;

class RolePermService
{
    public function __construct(protected DbPdo $Db, protected RolePermRepo $RolePermRepo) {}

    protected $roles = [];
    protected $permissionsByType = [];
    protected $rolesxPermissions = [];

    public $permissionTypes = ['create', 'read', 'edit', 'delete']; // Tipologie di permessi
    public $nomiTabella = ['create' => 'Creazione', 'read' => 'Lettura', 'edit' => 'Scrittura', 'delete' => 'Eliminazione']; // Tipologie di permessi


    public function getRoles(): ?array
    {
        if (!empty($this->roles)) {
            return $this->roles;
        }

        $this->roles = $this->RolePermRepo->getRoles();

        return $this->roles;
    }

    public function getPermissions(): ?array
    {
        if (!empty($this->permissionsByType)) {
            return $this->permissionsByType;
        }

        $permissions = $this->RolePermRepo->getPermissions();
        $permsByType = [];

        // Raggruppa i permessi per tipo (create, read, edit, delete)
        foreach ($this->permissionTypes as $type) {
            $permsByType[$type] = [];
        }

        foreach ($permissions as $perm) {
            $type = $this->permType($perm['name']);
            if (isset($permsByType[$type])) {
                $permsByType[$type][] = $perm;
            }
        }

        $this->permissionsByType = $permsByType;

        return $permsByType;
    }

    private function permType($permName): string
    {
        return match (true) {
            str_starts_with($permName, 'read') => 'read',
            str_starts_with($permName, 'edit') => 'edit',
            str_starts_with($permName, 'create') => 'create',
            str_starts_with($permName, 'delete') => 'delete',
            default => 'other'
        };
    }

    public function getRolexPermissions(): ?array
    {
        if (!empty($this->rolesxPermissions)) {
            return $this->rolesxPermissions;
        }

        $rolexPermissionsRaw = $this->RolePermRepo->getRolexPermissions();

        $organized = [];

        // Organizzo i permessi per ruolo
        foreach ($rolexPermissionsRaw as $rp) {
            $organized[$rp['role_id']][] = $rp['permission_id'];
        }

        $this->rolesxPermissions = $organized;

        return $organized;
    }

    public function roleHasPermission(int $roleId, int $permissionId): bool
    {
        $rolexPermissions = $this->getRolexPermissions();

        return in_array($permissionId, $rolexPermissions[$roleId] ?? []);
    }

    public function updateRolexPermissions(array $rolePermissions): bool
    {
        if (empty($rolePermissions)) {
            return false; // Nessun dato da aggiornare
        }

        try {
            $this->Db->beginTransaction();

            $this->RolePermRepo->emptyRolePermissions();

            foreach ($rolePermissions as $roleId => $perms) {
                $permIds = array_keys($perms); // Ottengo solo gli ID dei permessi
                $this->RolePermRepo->insertRolePermissions($roleId, $permIds);
            }

            return $this->Db->commit();
        } catch (\Exception $e) {
            if ($this->Db->inTransaction()) {
                $this->Db->rollBack();
            }

            error_log("Errore aggiornamento permessi: " . $e->getMessage());

            return false;
        }
    }

    public function createRole(string $roleName, int $weight): bool
    {
        return $this->RolePermRepo->createRole(strtolower($roleName), $weight);
    }

    public function updateRole(int $roleId, string $newName, int $newWeight): bool
    {
        return $this->RolePermRepo->updateRole($roleId, strtolower($newName), $newWeight);
    }

    public function deleteRole(int $roleId): bool
    {
        return $this->RolePermRepo->deleteRole($roleId);
    }

    public function createPermission(string $name, string $label, string $description): bool
    {
        return $this->RolePermRepo->createPermission(strtolower($name), $label, $description);
    }

    public function updatePermission(int $permissionId, string $newName, string $newLabel, string $newDescription): bool
    {
        return $this->RolePermRepo->updatePermission($permissionId, strtolower($newName), $newLabel, $newDescription);
    }

    public function deletePermission(int $permissionId): bool
    {
        return $this->RolePermRepo->deletePermission($permissionId);
    }
}
