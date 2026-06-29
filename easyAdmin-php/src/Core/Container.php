<?php

namespace App\Core;

/**
 * Classe Container
 * * Implementa un Dependency Injection Container (DIC) minimale.
 * Utilizza la Reflection API per analizzare le dipendenze dei costruttori
 * e istanziare automaticamente le classi necessarie.
 */
class Container
{
    /** @var array Memorizza le istanze già create (Pattern Singleton/Shared) */
    protected array $instances = [];

    /**
     * Risolve una classe e le sue dipendenze ricorsivamente.
     * * @param string $class Nome completo della classe (FQCN)
     * @return object Istanza della classe con dipendenze iniettate
     * @throws \ReflectionException Se la classe non esiste
     */
    public function get(string $class)
    {
        // Se l'istanza esiste già, la restituiamo (evita duplicati)
        if (isset($this->instances[$class])) {
            return $this->instances[$class];
        }

        $reflection = new \ReflectionClass($class);
        $constructor = $reflection->getConstructor();

        // Se non c'è un costruttore, istanziamo direttamente
        if (!$constructor) {
            return new $class();
        }

        // Analizziamo i parametri del costruttore
        $parameters = $constructor->getParameters();
        $dependencies = [];

        foreach ($parameters as $parameter) {
            $type = $parameter->getType();
            
            // Se il parametro ha un type-hint di una classe, lo risolviamo ricorsivamente
            if ($type && !$type->isBuiltin()) {
                $dependencies[] = $this->get($type->getName());
            }
        }

        // Creiamo l'istanza passando le dipendenze risolte
        return $this->instances[$class] = $reflection->newInstanceArgs($dependencies);
    }
}