<?php

namespace App\Core\Db;

/**
 * Configurazione Database
 */
class DatabaseConfig
{
    private string $accessoDB;
    private string $contratto;
    private string $host;
    private string $charset;

    public function __construct(string $accessoDB, string $contratto, string $host = 'localhost:3306', string $charset = 'utf8mb4')
    {
        $this->accessoDB = $accessoDB;
        $this->contratto = $contratto;
        $this->host = $host;
        $this->charset = $charset;
    }

    public function getAccessoDB(): string
    {
        return $this->accessoDB;
    }

    public function getUsername(): string
    {
        return 'usr' . $this->accessoDB;
    }

    public function getPassword(): string
    {
        $contratto = $this->contratto;

        if ($this->accessoDB == 'mitalia') {
           $passwordBase = 'psw' . $this->accessoDB;
        } else {
            $passwordBase = 'psw' . ucfirst($this->accessoDB);

            if (strlen($contratto) == 1) {
                $contratto = sprintf("0%s!", $contratto);
            } elseif (strlen($contratto) > 1 && strlen($contratto) < 4) {
                $contratto .= "!";
            }
        }

        return sprintf("%s.%s", $passwordBase, $contratto);
    }

    public function getDsn(): string
    {
        return sprintf("mysql:host=%s;dbname=%s;charset=%s", $this->host, $this->accessoDB, $this->charset);
    }

    public function getPdoOptions(): array
    {
        return [
            \PDO::ATTR_ERRMODE => \PDO::ERRMODE_EXCEPTION,
            \PDO::ATTR_DEFAULT_FETCH_MODE => \PDO::FETCH_ASSOC,
            \PDO::ATTR_PERSISTENT => false,
            \PDO::MYSQL_ATTR_INIT_COMMAND => "SET NAMES {$this->charset}"
        ];
    }
}
