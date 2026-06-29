<?php
require_once $_SERVER["DOCUMENT_ROOT"] . '/easyAdmin-php/bootstrap.php';
require_once PATH_SYS_FILE . "dashboard/dashboard_init.php";

$breadCrumbs->add("Dashboard Admin", "/easyAdmin-php/admin/dashboard.php");
$breadCrumbs->add("Api Tester", "/easyAdmin-php/admin/api-tester");

// Configurazione Tecnica
$config = [
    "url" => "https://fisherlandia.ilnuovosito.net/easyAdmin-php/api/users/user-permission.php",
    "payload" => [
        "action" => "has_permission",
        "user_id" => 33612,
        "permission" => "edit_inventario"
    ]
];

$apiDataJson = json_encode($config['payload']);

require_once  $pathTemplate . '/inc/AdmTplStart.php';
?>

<div class="container">
    <div class="row g-3">
        <div class="col-md-5">
            <div class="card rounded-0 border-secondary shadow-sm">
                <div class="card-header bg-dark text-white rounded-0 py-2 d-flex justify-content-between align-items-center">
                    <span class="fw-bold small text-uppercase" style="letter-spacing: 1px;">HTTP Request</span>
                    <span class="badge bg-primary">POST</span>
                </div>
                <div class="card-body bg-light">
                    <div class="mb-3">
                        <label class="form-label small fw-bold text-muted">ENDPOINT URL</label>
                        <input type="text" class="form-control form-control-sm rounded-0 font-monospace bg-white" value="<?php echo $config['url']; ?>" readonly>
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-bold text-muted">PAYLOAD (JSON)</label>
                        <pre class="bg-white p-3 border small font-monospace" style="min-height: 120px;"><?php echo json_encode($config['payload'], JSON_PRETTY_PRINT); ?></pre>
                    </div>

                    <button type="button"
                        id="btnExecute"
                        data-url="<?php echo $config['url']; ?>"
                        data-payload='<?php echo htmlspecialchars($apiDataJson, ENT_QUOTES); ?>'
                        class="btn btn-primary rounded-0 w-100 py-2 fw-bold text-uppercase shadow-sm">
                        <i class="bi bi-terminal me-2"></i> Execute Call
                    </button>
                </div>
            </div>
        </div>

        <div class="col-md-7">
            <div class="card rounded-0 border-secondary shadow-sm h-100">
                <div class="card-header bg-dark text-white rounded-0 py-2 d-flex justify-content-between align-items-center">
                    <span class="fw-bold small text-uppercase" style="letter-spacing: 1px;">Response Console</span>
                    <div id="statusIndicator">
                        <span class="badge bg-secondary">IDLE</span>
                    </div>
                </div>
                <div class="card-body p-0 bg-dark" style="min-height: 400px;">
                    <pre id="apires" class="m-0 p-3 text-success font-monospace small" style="white-space: pre-wrap; word-break: break-all;">// Waiting for execution...</pre>
                </div>
                <div class="card-footer bg-light py-1">
                    <small class="text-muted font-monospace" id="executionTime">Latency: -- ms</small>
                </div>
            </div>
        </div>
    </div>
</div>
<?
require_once $pathTemplate . "/inc/AdmTplEnd-1.php";
?>

<script>
    document.addEventListener('DOMContentLoaded', () => {
        const btn = document.getElementById('btnExecute');
        const consoleArea = document.getElementById('apires');
        const statusIndicator = document.getElementById('statusIndicator');
        const timeIndicator = document.getElementById('executionTime');

        btn.addEventListener('click', async () => {
            const url = btn.getAttribute('data-url');
            const payload = btn.getAttribute('data-payload');

            // Setup UI State
            btn.disabled = true;
            consoleArea.classList.remove('text-success', 'text-danger');
            consoleArea.innerText = "> Initializing fetch...\n> Sending POST request to endpoint...";
            statusIndicator.innerHTML = '<span class="badge bg-warning text-dark animate-pulse">PENDING</span>';

            const startTime = performance.now();

            try {
                const response = await fetch(url, {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json'
                    },
                    body: payload
                });

                const endTime = performance.now();
                const duration = (endTime - startTime).toFixed(2);
                timeIndicator.innerText = `Latency: ${duration} ms`;

                if (!response.ok) throw new Error(`HTTP_${response.status} (${response.statusText})`);

                const result = await response.json();

                // Success Output
                statusIndicator.innerHTML = '<span class="badge bg-success">200 OK</span>';
                consoleArea.classList.add('text-success');
                consoleArea.innerText = JSON.stringify(result, null, 4);

            } catch (error) {
                // Error Output
                statusIndicator.innerHTML = `<span class="badge bg-danger">ERROR</span>`;
                consoleArea.classList.add('text-danger');
                consoleArea.innerText = `> FATAL ERROR: ${error.message}\n> Stack trace: ${new Date().toISOString()}`;
            } finally {
                btn.disabled = false;
            }
        });
    });
</script>

<?
require_once $pathTemplate . "/inc/AdmTplEnd-2.php";
?>