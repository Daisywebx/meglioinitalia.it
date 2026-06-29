<?php

namespace App\View\Components;

class FlashMessage
{
    public static function addFlashMessage(string $type, string $message)
    {
        if (!isset($_SESSION['flash_messages'])) {
            $_SESSION['flash_messages'] = [];
        }

        $_SESSION['flash_messages'][] = [
            'type' => $type,
            'message' => $message
        ];
    }

    public static function getFlashMessages(): array
    {
        $messages = $_SESSION['flash_messages'] ?? [];
        unset($_SESSION['flash_messages']);
        return $messages;
    }

    public static function display()
    {
        $messages = self::getFlashMessages();
        $html = '';

        if (!empty($messages)) {
            foreach ($messages as $msg) {
                $html .= "<div class='alert alert-{$msg['type']}' id='alertMessage' role='alert'>{$msg['message']}</div>";
            }
        }
        
        echo $html;
    }
}
