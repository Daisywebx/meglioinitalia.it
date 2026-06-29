<?php

namespace App\Repositories\User;

use App\Core\Db\DbPdo;

class UserRepo
{
    public function __construct(protected DbPdo $Db) {}

    public function find(int $anagId): array
    {
        $sql = "SELECT * FROM anagrafica WHERE AnagraficaID = :anagid";

        return $this->Db->get($sql, ["anagid" => $anagId])[0];
    }

    public function getUserPermissions(int $anagId): array
    {
        $sql = "SELECT 
                users_permissions.name 
                FROM `users_userxrole` 
                JOIN users_rolexperm ON users_userxrole.role_id = users_rolexperm.role_id 
                JOIN users_permissions ON users_permissions.id = users_rolexperm.permission_id 
                WHERE users_userxrole.user_id = :anagid";

        $res = $this->Db->get($sql, ["anagid" => $anagId]) ?? [];

        return array_values($res);
    }
}
