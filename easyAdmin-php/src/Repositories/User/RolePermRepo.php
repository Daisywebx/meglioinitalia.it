<?php

namespace App\Repositories\User;

use App\Core\Db\DbPdo;

class RolePermRepo
{
    public function __construct(protected DbPdo $Db) {}

    public function getRoles(): ?array
    {
        $sql = "SELECT id, name, weight FROM users_roles ORDER BY weight DESC";
        return $this->Db->get($sql) ?? [];
    }

    public function getPermissions(): ?array
    {
        $sql = "SELECT id, name, label, description FROM users_permissions ORDER BY id";
        return $this->Db->get($sql) ?? [];
    }

    public function getRolexPermissions(): ?array
    {
        $sql = "SELECT urp.role_id, urp.permission_id FROM users_rolexperm urp";
        return $this->Db->get($sql) ?? [];
    }

    public function emptyRolePermissions()
    {
        $sql = "DELETE FROM users_rolexperm";
        $rowsAffected = $this->Db->execute($sql);

        return $rowsAffected > 0;
    }

    public function insertRolePermissions(int $roleId, array $permissionIds): void
    {
        // Inserisci i nuovi permessi
        $sql = "INSERT INTO users_rolexperm (role_id, permission_id) VALUES (:role_id, :permission_id)";

        foreach ($permissionIds as $permId) {
            $this->Db->execute($sql, ['role_id' => $roleId, 'permission_id' => $permId]);
        }
    }

    public function createRole(string $roleName, int $weight): bool
    {
        $sql = "INSERT INTO users_roles (name, weight) VALUES (:name, :weight)";
        $rowsAffected = $this->Db->execute($sql, ['name' => $roleName, 'weight' => $weight]);

        return $rowsAffected > 0;
    }

    public function updateRole(int $roleId, string $newName, int $newWeight): bool
    {
        $sql = "UPDATE users_roles SET name = :name, weight = :weight WHERE id = :id";
        $rowsAffected = $this->Db->execute($sql, ['name' => $newName, 'weight' => $newWeight, 'id' => $roleId]);

        return $rowsAffected > 0;
    }

    public function deleteRole(int $roleId): bool
    {
        // Cancellazione on cascade: la cancellazione del ruolo eliminerà automaticamente tutte le associazioni con i ruoli nella tabella users_rolexperm e tutte le associazioni con gli utenti nella tabella users_userxrole, grazie alla definizione delle chiavi esterne con ON DELETE CASCADE nel database.
        $sql = "DELETE FROM users_roles WHERE id = :id";
        $rowsAffected = $this->Db->execute($sql, ['id' => $roleId]);

        return $rowsAffected > 0;
    }

    public function createPermission(string $name, string $label, string $description): bool
    {
        $sql = "INSERT INTO users_permissions (name, label, description) VALUES (:name, :label, :description)";
        $rowsAffected = $this->Db->execute($sql, ['name' => $name, 'label' => $label, 'description' => $description]);

        return $rowsAffected > 0;
    }

    public function updatePermission(int $permissionId, string $newName, string $newLabel, string $newDescription): bool
    {
        $sql = "UPDATE users_permissions SET name = :name, label = :label, description = :description WHERE id = :id";
        $rowsAffected = $this->Db->execute($sql, ['name' => $newName, 'label' => $newLabel, 'description' => $newDescription, 'id' => $permissionId]);

        return $rowsAffected > 0;
    }

    public function deletePermission(int $permissionId): bool
    {
        // Cancellazione on cascade: la cancellazione del permsso eliminerà automaticamente tutte le associazioni con i permessi nella tabella users_rolexperm, grazie alla definizione delle chiavi esterne con ON DELETE CASCADE nel database.
        $sql = "DELETE FROM users_permissions WHERE id = :id";
        $rowsAffected = $this->Db->execute($sql, ['id' => $permissionId]);

        return $rowsAffected > 0;
    }
}
