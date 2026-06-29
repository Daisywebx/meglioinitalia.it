<?php

namespace App\Services\User;

use App\Entities\UserEntity;
use App\Repositories\User\UserRepo;
use App\Core\Db\DbPdo;

class UserService
{
    public function __construct(protected DbPdo $Db, protected UserRepo $UserRepo) {}

    public function loadUser(int $id): UserEntity
    {
        $userData = $this->UserRepo->find($id);

        $user = new UserEntity(
            $userData['AnagraficaID'],
            $userData['Nome'],
            $userData['Nick'],
            $userData['Email'],
            $userData['TipoUtente']
        );

        $permissions = $this->UserRepo->getUserPermissions($user->getId());

        $user->setPermissions($permissions);

        return $user;
    }
}
