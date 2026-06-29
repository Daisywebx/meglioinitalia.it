<?php

namespace App\Controllers\Admin;

use App\Core\View;
use App\View\Components\BreadCrumbs;

class DashboardController
{
    public function viewDashboard()
    {
        $breadcrumbs = new BreadCrumbs(['Pannello di Controllo' => '/']);
        $breadcrumbs->add("Dashboard Admin", "/admin/dashboard.php");

        // Se volessi aggiungere degli script dovrei fare: 
        // View::addScript('/js/backend/prodotti-editor.js');

        View::render('dashboard', 'Dashboard Admin', layout: 'admin');
    }
}
