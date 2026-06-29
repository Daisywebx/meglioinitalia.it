<?php

namespace App\Entities;

class UserEntity
{
    public function __construct(
        protected ?int $id = null,
        protected ?string $name = null,
        protected ?string $nick = null,
        protected ?string $email = null,
        protected ?int $weight = null,
        private ?array $permissions = []
    ) {}

    // Getters
    public function getId(): ?int
    {
        return $this->id;
    }

    public function getName(): ?string
    {
        return $this->name;
    }

    public function getNick(): ?string
    {
        return $this->nick;
    }

    public function getEmail(): ?string
    {
        return $this->email;
    }

    public function getWeight(): ?int
    {
        return $this->email;
    }


    // Setters
    public function setId(int $anagId)
    {
        $this->id = $anagId;
    }

    public function setName(string $name)
    {
        $this->id = $name;
    }

    public function setNick(string $nick = "")
    {
        $this->id = $nick;
    }

    public function setEmail(string $email = "")
    {
        $this->id = $email;
    }

    public function setWeight(int $weight = 0)
    {
        $this->weight = $weight;
    }


    // Gestione permessi
    public function setPermissions(array $permissions): void
    {
        $this->permissions = $permissions;
    }

    public function can(string $permissionName): bool
    {
        return in_array($permissionName, array_column($this->permissions, 'name'));
    }
}
