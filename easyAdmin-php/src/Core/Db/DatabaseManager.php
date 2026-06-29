<?php

namespace App\Core\Db;

use App\Core\Db\DbPdo;
use App\Core\Db\DatabaseConfig;
use App\Core\Db\DbPdoFactory;

// ===== DatabaseManager con connessioni multiple  =====

class DatabaseManager
{
    // Array di istanze invece di singola istanza
    private static array $instances = [];
    private static array $configurations = [];
    private static ?string $defaultConnection = null;

    /**
     * Registra una configurazione database con un nome, Per usare la connessione ed eseguire query, basterà fare: 
     * $Db = DatabaseManager::getInstance(); 
     * $Db->exec("INSERT INTO users...", $dati);
     * Se volessi aggiungere connessioni diverse:
     * DatabaseManager::addConnection('main', $cnfSitoPrincipale, $contratto1, true);
     * DatabaseManager::addConnection('archivio', $cnfSitoArchivio, $contratto2);
     * DatabaseManager::addConnection('logs', $cnfSitoLogs, $contratto3);
     * Poi posso usare le diverse connessioni passando il loro nome come argomento di getInstance
     * $dbMain = DatabaseManager::getInstance('main');
     * $dbArchive = DatabaseManager::getInstance('archive');
     *
     * @param  mixed $name
     * @param  mixed $accessoDB
     * @param  mixed $contratto
     * @param  mixed $isDefault
     * @return void
     */
    public static function addConnection(string $name, string $accessoDB, string $contratto, bool $isDefault = false): void
    {
        if (empty($accessoDB)) {
            throw new \InvalidArgumentException("Configurazione AccessoDB non valida per: $name");
        }

        self::$configurations[$name] = new DatabaseConfig($accessoDB, $contratto);

        if ($isDefault || self::$defaultConnection === null) {
            self::$defaultConnection = $name;
        }

        //echo "✅ Configurazione '$name' registrata\n";
    }

    /**
     * Ottiene istanza per connessione specifica (o default)
     */
    public static function getInstance(?string $connectionName = null): DbPdo
    {
        // Se non specificato, usa la connessione default
        if ($connectionName === null) {
            if (self::$defaultConnection === null) {
                throw new \RuntimeException("Nessuna connessione di default configurata");
            }
            $connectionName = self::$defaultConnection;
        }

        // Se non esiste la configurazione
        if (!isset(self::$configurations[$connectionName])) {
            throw new \RuntimeException("Connessione '$connectionName' non configurata");
        }

        // Se non esiste ancora l'istanza, creala (lazy loading per ogni connessione)
        if (!isset(self::$instances[$connectionName])) {
            //echo "🔄 Connessione attiva: $connectionName\n";

            $config = self::$configurations[$connectionName];
            $instance = DbPdoFactory::createFromConfig($config);


            if ($instance === null) {
                throw new \RuntimeException("Impossibile creare connessione: $connectionName");
            }

            self::$instances[$connectionName] = $instance;
        } else {
            //echo "♻️ Riutilizzo connessione: $connectionName\n";
        }

        return self::$instances[$connectionName];
    }

    /**
     * Lista tutte le connessioni registrate
     */
    public static function getConnections(): array
    {
        return array_keys(self::$configurations);
    }

    /**
     * Chiudi una specifica connessione
     */
    public static function closeConnection(string $connectionName): void
    {
        if (isset(self::$instances[$connectionName])) {
            self::$instances[$connectionName]->closeDbPdo();
            unset(self::$instances[$connectionName]);
            //echo "❌ Connessione '$connectionName' chiusa\n";
        }
    }

    /**
     * Chiudi tutte le connessioni
     */
    public static function closeAllConnections(): void
    {
        foreach (self::$instances as $name => $instance) {
            $instance->closeDbPdo();
        }
        self::$instances = [];
        //echo "❌ Tutte le connessioni chiuse\n";
    }

    /**
     * Reset completo (per test)
     */
    public static function reset(): void
    {
        self::closeAllConnections();
        self::$configurations = [];
        self::$defaultConnection = null;
    }
}
