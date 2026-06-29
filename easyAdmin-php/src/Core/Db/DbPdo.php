<?php
declare(strict_types=1);

namespace App\Core\Db;

use PDO;
use PDOException;
use PDOStatement;
use RuntimeException;
use Throwable;

class DbPdo
{
    protected ?PDO $pdo = null;

    public function __construct(PDO $pdo)
    {
        $this->pdo = $pdo;
        $this->configurePdo($pdo);
    }

    protected function configurePdo(PDO $pdo): void
    {
        $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
        $pdo->setAttribute(PDO::ATTR_DEFAULT_FETCH_MODE, PDO::FETCH_ASSOC);
    }

    protected function requireConnection(): PDO
    {
        if (!$this->pdo instanceof PDO) {
            throw new RuntimeException('Connessione PDO non attiva.');
        }

        return $this->pdo;
    }

    protected function prepareAndExecute(string $query, array $params = []): PDOStatement
    {
        $stmt = $this->requireConnection()->prepare($query);

        if (!$stmt instanceof PDOStatement) {
            throw new RuntimeException('Impossibile preparare la query PDO.');
        }

        $stmt->execute($params);

        return $stmt;
    }

    // SELECT multiplo
    public function getDbData(string $query, array $params = []): ?array
    {
        try {
            $data = $this->prepareAndExecute($query, $params)->fetchAll();
            return $data ?: null;
        } catch (PDOException $e) {
            error_log("PDO getDbData error: {$e->getMessage()} | Query: {$query}");
            return null;
        }
    }

    // SELECT singolo record
    public function getDbRow(string $query, array $params = []): ?array
    {
        try {
            $row = $this->prepareAndExecute($query, $params)->fetch();
            return $row ?: null;
        } catch (PDOException $e) {
            error_log("PDO getDbRow error: {$e->getMessage()} | Query: {$query}");
            return null;
        }
    }

    // SELECT singolo valore
    public function getDbValue(string $query, array $params = []): mixed
    {
        try {
            $value = $this->prepareAndExecute($query, $params)->fetchColumn();
            return $value !== false ? $value : null;
        } catch (PDOException $e) {
            error_log("PDO getDbValue error: {$e->getMessage()} | Query: {$query}");
            return null;
        }
    }

    // INSERT / UPDATE / DELETE
    public function setDbData(string $query, array $params = []): int|false
    {
        try {
            $stmt = $this->prepareAndExecute($query, $params);
            return $stmt->rowCount();
        } catch (PDOException $e) {
            error_log("PDO setDbData error: {$e->getMessage()} | Query: {$query}");
            return false;
        }
    }

    // INSERT con ritorno ultimo ID
    public function insertData(string $query, array $params = []): string|false
    {
        try {
            $this->prepareAndExecute($query, $params);
            return $this->requireConnection()->lastInsertId();
        } catch (PDOException $e) {
            error_log("PDO insertData error: {$e->getMessage()} | Query: {$query}");
            return false;
        }
    }

    // Ultimo ID inserito
    public function lastInsertId(): string
    {
        return $this->requireConnection()->lastInsertId();
    }

    // Conta righe
    public function countRows(string $table, string $where = '', array $params = []): int
    {
        $query = "SELECT COUNT(*) FROM {$table}";
        if ($where !== '') {
            $query .= " WHERE {$where}";
        }

        $count = $this->getDbValue($query, $params);
        return (int) ($count ?? 0);
    }

    // Verifica esistenza record
    public function exists(string $table, string $where, array $params = []): bool
    {
        return $this->countRows($table, $where, $params) > 0;
    }

    // Transazioni base
    public function beginTransaction(): bool
    {
        try {
            return $this->requireConnection()->beginTransaction();
        } catch (PDOException $e) {
            error_log("PDO beginTransaction error: {$e->getMessage()}");
            return false;
        }
    }

    public function commit(): bool
    {
        try {
            $pdo = $this->requireConnection();

            if (!$pdo->inTransaction()) {
                return false;
            }

            return $pdo->commit();
        } catch (PDOException $e) {
            error_log("PDO commit error: {$e->getMessage()}");
            return false;
        }
    }

    public function rollBack(): bool
    {
        try {
            $pdo = $this->requireConnection();

            if (!$pdo->inTransaction()) {
                return false;
            }

            return $pdo->rollBack();
        } catch (PDOException $e) {
            error_log("PDO rollBack error: {$e->getMessage()}");
            return false;
        }
    }

    // Transazione con callback
    public function transaction(callable $callback): mixed
    {
        $pdo = $this->requireConnection();
        $startedHere = false;

        try {
            if (!$pdo->inTransaction()) {
                $pdo->beginTransaction();
                $startedHere = true;
            }

            $result = $callback($this);

            if ($startedHere && $pdo->inTransaction()) {
                $pdo->commit();
            }

            return $result;
        } catch (Throwable $e) {
            if ($startedHere && $pdo->inTransaction()) {
                $pdo->rollBack();
            }

            error_log("Transaction failed: {$e->getMessage()}");
            throw $e;
        }
    }

    // Informazioni connessione
    public function getConnectionInfo(): array
    {
        $pdo = $this->requireConnection();

        return [
            'driver' => $pdo->getAttribute(PDO::ATTR_DRIVER_NAME),
            'server_version' => $pdo->getAttribute(PDO::ATTR_SERVER_VERSION),
            'connection_status' => $pdo->getAttribute(PDO::ATTR_CONNECTION_STATUS),
        ];
    }

    // Verifica connessione attiva
    public function isConnected(): bool
    {
        if (!$this->pdo instanceof PDO) {
            return false;
        }

        try {
            $this->pdo->query('SELECT 1');
            return true;
        } catch (PDOException) {
            return false;
        }
    }

    // Chiudi connessione
    public function closeDbPdo(): void
    {
        $this->pdo = null;
    }

    // Ottieni istanza PDO nativa
    public function getPdo(): PDO
    {
        return $this->requireConnection();
    }
}