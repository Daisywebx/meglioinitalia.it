<!doctype html>
<html lang="<?= $activeLangTLD ?>" class="h-100">

<head>
  <title><?= $pageMetaTitle ?></title>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
  <?php require_once __DIR__ . '/style.php'; ?>
</head>

<body class="<?= $cssBodyClass ?>">
  <?php require_once __DIR__ . '/sidebar.php'; ?>
  <main id="page-cont" class="flex-shrink-0" role="main">
    <?php
    require_once __DIR__ . '/header.php';
    require_once __DIR__ . '/titolo.php';
    ?>
    <div id="contenuto" class="<?= $cnfAdminStileGriglia ?>">