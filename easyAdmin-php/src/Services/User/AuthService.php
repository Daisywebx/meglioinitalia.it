<?php

namespace App\Services\User;

use App\Entities\UserEntity;

class AuthService
{
    private ?UserEntity $currentUser = null;
    private ?UserEntity $currentAgente = null; // Se voglio navigare come altro agente nel mentre sono loggato

    public function __construct(
        protected UserService $userService
    ) {
        // Avviamo la sessione se non è già attiva
        if (session_status() === PHP_SESSION_NONE) {
            session_start();
        }
    }

    /**
     * Ritorna l'oggetto UserEntity loggato o null
     */
    public function user(): ?UserEntity
    {
        // Se l'abbiamo già caricato in questa richiesta, lo ritorniamo (Caching)
        if ($this->currentUser !== null) {
            return $this->currentUser;
        }

        $userId = $_SESSION['user_id'] ?? null;

        if (!$userId) {
            // Valori del cookie in formato associativo (es. ["ID" => 123, "name" => "Mario Rossi"])
            parse_str($_COOKIE['user'], $cookieValues);

            if (!isset($cookieValues['ID']))
                return null;

            $this->setUid($cookieValues['ID']);

            $userId = $_SESSION['user_id'];
        }

        // Chiediamo al UserService di caricarlo (con permessi e dati)
        $this->currentUser = $this->userService->loadUser((int)$userId);

        return $this->currentUser;
    }

    /**
     * Ritorna l'oggetto UserEntity per l'agente.
     */
    public function agente(): ?UserEntity
    {
        if ($this->currentUser === null) {
            $this->currentUser = $this->user();
        }

        if ($this->currentUser === null) {
            return null;
        }

        // Se l'abbiamo già caricato in questa richiesta, lo ritorniamo (Caching)
        if ($this->currentAgente !== null) {
            return $this->currentAgente;
        }

        $agenteId = $_SESSION['agente_id'] ?? null;

        if (!$agenteId) {
            return null;
        }

        // Chiediamo al UserService di caricarlo (con permessi e dati)
        $this->currentAgente = $this->userService->loadUser((int)$agenteId);

        return $this->currentAgente;
    }

    public function setAgente(?int $agenteId = null): bool
    {
        if (!$agenteId)
            return false;

        // Chiediamo al UserService di caricarlo (con permessi e dati)
        $agente = $this->userService->loadUser($agenteId);

        if ($this->checkAgente($agente) === false)
            return false;

        $this->currentAgente = $this->userService->loadUser($agenteId);

        $_SESSION['agente_id'] = $agenteId;

        return true;
    }

    private function checkAgente(?UserEntity $agente = null): bool
    {
        return isset($agente) && ($agente->getWeight() <= $this->currentUser->getWeight());
    }


    public function check(): bool
    {
        return isset($_SESSION['user_id']);
    }

    public function setUid(int $userId): void
    {
        $_SESSION['user_id'] = $userId;
    }

    public function unsetUid(): void
    {
        unset($_SESSION['user_id']);
        unset($_SESSION['agente_id']);

        $this->currentUser = null;
        $this->currentAgente = null;
    }
}
