<?php

namespace App\Core\Db;

use App\Core\Config\ConfigHandler;
use App\Core\Db\DbPdo;
use App\Core\Db\DatabaseConfig;

/**
 * Factory per la creazione di DbPdo
 */
class DbPdoFactory
{
    /**
     * Crea un'istanza DbPdo da configurazione del sito
     */
    public static function createFromSiteConfig(): ?DbPdo
    {
        $Cnf = ConfigHandler::getInstance();

        $accessoDb = $Cnf->get('AccessoDB');
        $contratto = $Cnf->get('Ccontratto');

        if ($accessoDb === '') {
            error_log("Configurazione sito mancante o AccessoDB non definito");
            return null;
        }

        if ($contratto === '') {
            error_log("Parametro contratto mancante");
            return null;
        }

        $config = new DatabaseConfig($accessoDb, $contratto);
        return self::createFromConfig($config);
    }

    /**
     * Crea un'istanza DbPdo da oggetto DatabaseConfig
     */
    public static function createFromConfig(DatabaseConfig $config): ?DbPdo
    {
        try {
            $pdo = new \PDO(
                $config->getDsn(),
                $config->getUsername(),
                $config->getPassword(),
                $config->getPdoOptions()
            );

            return new DbPdo($pdo);
        } catch (\PDOException $e) {
            error_log("Errore connessione PDO: " . $e->getMessage());
            return null;
        }
    }

    /**
     * Crea un'istanza DbPdo da AltDbConn_pdo (compatibilità con il tuo codice esistente)
     */
/*     public static function createFromAltDbConn(AltDbConn_pdo $connector): ?DbPdo
    {
        $pdo = $connector->getConnection();
        if (!$pdo instanceof \PDO) {
            error_log("Tentativo di creazione DbPdo senza una connessione valida.");
            return null;
        }
        return new DbPdo($pdo);
    } */

    /**
     * Crea un'istanza DbPdo con parametri diretti
     */
    public static function create(string $accessoDB, string $contratto, string $host = 'localhost:3306'): ?DbPdo
    {
        $config = new DatabaseConfig($accessoDB, $contratto, $host);
        return self::createFromConfig($config);
    }
}
