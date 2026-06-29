<?php
function attr_if($attr, $condition, $value = null)
{
    if (!$condition) {
        return '';
    }

    if ($value === null) {
        return " {$attr}=\"{$attr}\"";
    }

    return " {$attr}=\"{$value}\"";
}
function selected($value, $current)
{
    return attr_if('selected', $value === $current);
}

function checked($value, $current)
{
    return attr_if('checked', $value === $current);
}

function disabled($condition)
{
    return attr_if('disabled', $condition);
}

function readonly($condition)
{
    return attr_if('readonly', $condition);
}

function required($condition = true)
{
    return attr_if('required', $condition);
}


// VALORI SELEZIONATI
// Esempio: htmlAttrByValue(null, true, 'checked') // → checked
// Esempio: htmlAttrByValue('option1', 'option1', 'selected') // → selected
// Esempio: htmlAttrByValue('option2', ['option1', 'option2'], 'selected') // → selected
function htmlAttrByValue($inputValue, $currentValue, $attribute = 'checked', $defaultValue = null)
{
    // Se il valore attivo è nullo, uso il valore di default
    if (is_null($currentValue) && !is_null($defaultValue)) {
        $currentValue = $defaultValue;
    }

    // Valori booleani come toggle (true/false)
    if (is_bool($currentValue)) {
        return $currentValue ? " $attribute" : '';
    }

    // Valori multipli
    if (is_array($currentValue)) {
        return in_array($inputValue, $currentValue) ? " $attribute" : '';
    }

    // Confronto semplice
    return ($inputValue == $currentValue) ? " $attribute" : '';
}

function htmlClassActive($inputValue, $currentValue, $defaultValue = null, $className = 'active')
{
    // Usa il default se il valore attivo è nullo
    if (is_null($currentValue) && !is_null($defaultValue)) {
        $currentValue = $defaultValue;
    }

    // Array multipli (es. tab attivi o filtri multipli)
    if (is_array($currentValue)) {
        return in_array($inputValue, $currentValue) ? " $className" : '';
    }

    // Boolean toggle (es. true = attivo)
    if (is_bool($currentValue)) {
        return $currentValue ? " $className" : '';
    }

    // Confronto diretto
    return ($inputValue == $currentValue) ? " $className" : '';
}

// getClassAttribute('home', $currentPage, null, ['active','show'], 'nav-link') 
// <a class="nav-link active show">Home</a>
// Restituisce: class="nav-link active show"
function getClassAttribute($inputValue, $currentValue, $defaultValue = null, $classes = ['active', 'show'], $baseClass = '')
{
    $extraClasses = trim(getActiveClasses($inputValue, $currentValue, $defaultValue, $classes));
    $allClasses = trim($baseClass . ' ' . $extraClasses);
    return $allClasses ? ' class="' . htmlspecialchars($allClasses) . '"' : '';
}

// getActiveClasses(null, true, null, ['active','show']) // → "active show"
// filtri multipli: getActiveClasses('home', ['home','news'], null, ['active']) // → "active"
function getActiveClasses($inputValue, $currentValue, $defaultValue = null, $classes = ['active']) {
    // Se il valore corrente è nullo, usa il default
    if (is_null($currentValue) && !is_null($defaultValue)) {
        $currentValue = $defaultValue;
    }

    $output = [];

    // Boolean toggle → tutte le classi attive
    if (is_bool($currentValue)) {
        if ($currentValue) {
            $output = $classes;
        }
        return implode(' ', $output);
    }

    // Array multipli → attivo se l'input è dentro l'array
    if (is_array($currentValue)) {
        if (in_array($inputValue, $currentValue)) {
            $output = $classes;
        }
        return implode(' ', $output);
    }

    // Confronto semplice
    if ($inputValue == $currentValue) {
        $output = $classes;
    }

    return implode(' ', $output);
}
