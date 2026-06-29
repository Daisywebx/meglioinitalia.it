<?php

/* 
Esempio di utilizzo:

$bc = new BreadCrumbs();
echo $bc->add('Home', '/')
        ->add('Prodotti', '/products')
        ->add('Smartphone') // L'ultimo senza URL è l'attivo
        ->display();
        
*/

namespace App\View\Components;

use App\Core\View;

class BreadCrumbs
{
    private array $items = [];

    public function __construct(array $initialItems = [])
    {
        foreach ($initialItems as $label => $url) {
            $this->add($label, $url);
        }
    }

    /**
     * Aggiunge un elemento al breadcrumb
     */
    public function add(string $label, string $url = ''): self
    {
        $this->items[] = [
            'label' => $label,
            'url'   => $url
        ];
        return $this;
    }

    public function display()
    {
        if (empty($this->items)) {
            return "";
        }

        return View::component("breadcrumbs", [
            'breadcrumbs' => $this->items
        ]);
    }
}
