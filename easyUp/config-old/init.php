<?php

// Initialization file
// Last edit: 21/07/2022

// Configuration files
require __DIR__ . '/config.php';
require __DIR__ . '/cookieSession.php';
require __DIR__ . '/dbConn.php';

// Helpers
require __DIR__ . '/../../app/Helpers/ConfigHandler.php';
require __DIR__ . '/../../app/Helpers/ConfigHandler2.php';

// Database operations
require __DIR__ . '/../../app/Data/Db.php';

// Exceptions
require __DIR__ . '/../../app/Exception/UploadException.php';

// General purpose operations
require __DIR__ . '/../../app/other/libraries/PHP/MLG.php';