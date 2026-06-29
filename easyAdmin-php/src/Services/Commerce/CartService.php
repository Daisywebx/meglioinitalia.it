<?php

namespace App\Services\Commerce;

use App\Repositories\Commerce\CartRepo;
use App\Entities\Commerce\CartEntity;

class CartService
{    
    public function __construct(private \Db $Db, protected CartRepo $CartRepo)
    {
    }

    public function showCart(?int $agenteID = 0, ?int $anagraficaID = 0): array
    {
        $cartRes = $this->CartRepo->getCart($agenteID, $anagraficaID);
        $cart = [];

        foreach ($cartRes as $row) {
            $cart[] = $this->toObj($row);
        }

        return $cart;
    }

    public function showCartItem(int $cartRigaID): CartEntity
    {
        $cartItemRes = $this->CartRepo->getCartItem($cartRigaID);
        $cartItem = $this->toObj($cartItemRes[0]);

        return $cartItem;
    }

    public function addItem(CartEntity $item): bool
    {
        return $this->CartRepo->addItem($item);
    }

    public function removeItem(?int $agenteID, ?int $anagraficaID, ?int $cartRigaID): bool
    {
        return $this->CartRepo->deleteItem($agenteID, $anagraficaID, $cartRigaID);
    }


    public function toObj(array $row): CartEntity
    {
        $cartItem = new CartEntity();

        foreach ($row as $key => $value) {
            if (property_exists($cartItem, $key)) {
                $cartItem->$key = $value;
            }
        }

        return $cartItem;
    }
}