<?php

require_once __DIR__ . "/../../config/cnfBasics.php";

require_once __DIR__ . "/../../dashboard/dashboard_init.php";

require_once __DIR__ . "/inc/templateStart.php";

?>

<div class="container">
    <?php
    // Contenuto della view che voglio caricare
    echo $content;
    ?>
</div>

<?php

require_once __DIR__ . "/inc/templateEnd-1.php";

// Script custom, devono essere inseriti all'interno della cartella js
echo \App\Core\View::renderScripts();

require_once __DIR__ . "/inc/templateEnd-2.php";
