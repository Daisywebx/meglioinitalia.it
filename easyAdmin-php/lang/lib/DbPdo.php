<?php
/* 

DB CONNECTOR - pdo

- getDbValue(): Per recuperare un singolo valore (utile per COUNT, MAX, etc.)
- insertData(): Combina INSERT e ritorno dell'ID inserito
- countRows() e exists(): Metodi di utilità per verifiche rapide
- transaction(): Gestisce transazioni con callback per un codice più pulito
- Logging migliorato: Include la query nell'errore per debugging più facile
- setDbData() migliorato: Ritorna il numero di righe affette invece di solo true/false
- Metodi di utilità: Per verificare connessione e ottenere info del database

Ultima modifica: 2025-07-20
Effettuata da: Silvia

*/

class DbPdo
{
    protected ?PDO $pdo;
    
    public function __construct(PDO $pdo)
    {
        $this->pdo = $pdo;
        $this->pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
        $this->pdo->setAttribute(PDO::ATTR_DEFAULT_FETCH_MODE, PDO::FETCH_ASSOC);
    }
    
    // SELECT multiplo
    public function getDbData(string $query, array $params = []): ?array
    {
        try {
            $stmt = $this->pdo->prepare($query);
            $stmt->execute($params);
            $data = $stmt->fetchAll(PDO::FETCH_ASSOC);
            return $data ?: null;
        } catch (PDOException $e) {
            error_log("PDO getDbData error: " . $e->getMessage() . " Query: " . $query);
            return null;
        }
    }
    
    // SELECT singolo record
    public function getDbRow(string $query, array $params = []): ?array
    {
        try {
            $stmt = $this->pdo->prepare($query);
            $stmt->execute($params);
            $row = $stmt->fetch(PDO::FETCH_ASSOC);
            return $row ?: null;
        } catch (PDOException $e) {
            error_log("PDO getDbRow error: " . $e->getMessage() . " Query: " . $query);
            return null;
        }
    }
    
    // SELECT singolo valore
    public function getDbValue(string $query, array $params = []): mixed
    {
        try {
            $stmt = $this->pdo->prepare($query);
            $stmt->execute($params);
            $value = $stmt->fetchColumn();
            return $value !== false ? $value : null;
        } catch (PDOException $e) {
            error_log("PDO getDbValue error: " . $e->getMessage() . " Query: " . $query);
            return null;
        }
    }
    
    // INSERT/UPDATE/DELETE con conteggio righe affette
    public function setDbData(string $query, array $params = []): int|false
    {
        try {
            $stmt = $this->pdo->prepare($query);
            $success = $stmt->execute($params);
            return $success ? $stmt->rowCount() : false;
        } catch (PDOException $e) {
            error_log("PDO setDbData error: " . $e->getMessage() . " Query: " . $query);
            return false;
        }
    }
    
    // INSERT con ritorno dell'ID inserito
    public function insertData(string $query, array $params = []): string|false
    {
        try {
            $stmt = $this->pdo->prepare($query);
            $success = $stmt->execute($params);
            return $success ? $this->pdo->lastInsertId() : false;
        } catch (PDOException $e) {
            error_log("PDO insertData error: " . $e->getMessage() . " Query: " . $query);
            return false;
        }
    }
    
    // Ultimo ID inserito
    public function lastInsertId(): string
    {
        return $this->pdo->lastInsertId();
    }
    
    // Conta righe
    public function countRows(string $table, string $where = '', array $params = []): int
    {
        $query = "SELECT COUNT(*) FROM {$table}";
        if ($where) {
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
    
    // Transazioni
    public function beginTransaction(): bool
    {
        try {
            return $this->pdo->beginTransaction();
        } catch (PDOException $e) {
            error_log("PDO beginTransaction error: " . $e->getMessage());
            return false;
        }
    }
    
    public function commit(): bool
    {
        try {
            return $this->pdo->commit();
        } catch (PDOException $e) {
            error_log("PDO commit error: " . $e->getMessage());
            return false;
        }
    }
    
    public function rollBack(): bool
    {
        try {
            return $this->pdo->rollBack();
        } catch (PDOException $e) {
            error_log("PDO rollBack error: " . $e->getMessage());
            return false;
        }
    }
    
    // Esegui transazione con callback
    public function transaction(callable $callback): mixed
    {
        $this->beginTransaction();
        
        try {
            $result = $callback($this);
            $this->commit();
            return $result;
        } catch (Exception $e) {
            $this->rollBack();
            error_log("Transaction failed: " . $e->getMessage());
            throw $e;
        }
    }
    
    // Ottieni informazioni sulla connessione
    public function getConnectionInfo(): array
    {
        return [
            'driver' => $this->pdo->getAttribute(PDO::ATTR_DRIVER_NAME),
            'server_version' => $this->pdo->getAttribute(PDO::ATTR_SERVER_VERSION),
            'connection_status' => $this->pdo->getAttribute(PDO::ATTR_CONNECTION_STATUS)
        ];
    }
    
    // Verifica se la connessione è attiva
    public function isConnected(): bool
    {
        try {
            $this->pdo->query('SELECT 1');
            return true;
        } catch (PDOException $e) {
            return false;
        }
    }
    
    // Chiudi connessione
    public function closeDbPdo(): void
    {
        $this->pdo = null;
    }
    
    // Ottieni istanza PDO (per operazioni avanzate)
    public function getPdo(): ?PDO
    {
        return $this->pdo;
    }
}


///ESEMPIO
//$db = new DbPdo($pdo);

// Esempi di utilizzo
// $users = $db->getDbData("SELECT * FROM users WHERE active = ?", [1]);
// $user = $db->getDbRow("SELECT * FROM users WHERE id = ?", [123]);
// $count = $db->getDbValue("SELECT COUNT(*) FROM users");

// // Inserimento con ID
// $newUserId = $db->insertData("INSERT INTO users (name, email) VALUES (?, ?)", ['Mario', 'mario@example.com']);

// // Transazione con callback
// $result = $db->transaction(function($db) {
//     $db->setDbData("UPDATE accounts SET balance = balance - 100 WHERE id = ?", [1]);
//     $db->setDbData("UPDATE accounts SET balance = balance + 100 WHERE id = ?", [2]);
//     return true;
// });