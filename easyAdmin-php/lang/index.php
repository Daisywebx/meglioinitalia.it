<?php 
require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/init-new.php.php.php';
require_once PATH_SYS_FILE . "dashboard/dashboard_init.php";
require_once PATH_SYS_FILE . "app/Db/dbConnConfig.php'; 
?>
<!doctype html>
<html lang="it">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Gestione Traduzioni (cnflang)</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
  <style>
    .max-w-520{max-width:520px}
    .diff-cell { white-space: pre-wrap; }
    .table thead th.sticky { position: sticky; top: 0; z-index: 1; }
  </style>
</head>
<body class="bg-body-tertiary">
<div class="container py-4">
  <ul class="nav nav-tabs mb-3" id="mainTabs" role="tablist">
    <li class="nav-item"><button class="nav-link active" data-bs-toggle="tab" data-bs-target="#pane-crud" type="button">Gestione</button></li>
    <li class="nav-item"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#pane-missing" type="button">Chiavi mancanti</button></li>
    <li class="nav-item"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#pane-diff" type="button">Differenze</button></li>
  </ul>

  <div class="tab-content">
    <!-- CRUD pane -->
    <div class="tab-pane fade show active" id="pane-crud">
      <div class="d-flex align-items-center mb-3">
        <h1 class="h4 mb-0">Gestione Traduzioni</h1>
        <div class="ms-auto">
          <button id="btnBuild" class="btn btn-outline-primary">Rigenera file lingue</button>
          <button id="btnNew" class="btn btn-primary ms-2">Nuova etichetta</button>
        </div>
      </div>

      <div class="card shadow-sm">
        <div class="card-body">
          <form id="filterForm" class="row g-2 align-items-end">
            <div class="col-md-3">
              <label class="form-label">Lingua</label>
              <select id="f_lang" class="form-select"></select>
            </div>
            <div class="col-md-3">
              <label class="form-label">ModuloID</label>
              <input type="number" id="f_mod" class="form-control" placeholder="0">
            </div>
            <div class="col-md-4">
              <label class="form-label">Cerca</label>
              <input type="search" id="f_q" class="form-control" placeholder="chiave o valore...">
            </div>
            <div class="col-md-2 text-end">
              <button class="btn btn-secondary w-100" type="submit">Filtra</button>
            </div>
          </form>
        </div>
      </div>

      <div class="card mt-3 shadow-sm">
        <div class="table-responsive">
          <table class="table table-hover align-middle mb-0" id="tbl">
            <thead class="table-light">
              <tr>
                <th style="width:70px">ID</th>
                <th>Lingua</th>
                <th>Chiave</th>
                <th>Valore</th>
                <th style="width:110px">Modulo</th>
                <th style="width:130px"></th>
              </tr>
            </thead>
            <tbody></tbody>
          </table>
        </div>
        <div class="card-footer d-flex align-items-center">
          <div class="small text-muted" id="countInfo"></div>
          <nav class="ms-auto"><ul class="pagination mb-0" id="pager"></ul></nav>
        </div>
      </div>
    </div>

    <!-- Missing pane -->
    <div class="tab-pane fade" id="pane-missing">
      <div class="d-flex align-items-center mb-3">
        <h2 class="h5 mb-0">Chiavi mancanti per lingua</h2>
        <div class="ms-auto d-flex gap-2">
          <button id="btnMissingCSV" class="btn btn-outline-secondary btn-sm">Esporta CSV</button>
        </div>
      </div>
      <div class="card shadow-sm">
        <div class="card-body">
          <form id="missingForm" class="row g-2 align-items-end">
            <div class="col-md-3">
              <label class="form-label">Lingua base (opzionale)</label>
              <select id="m_base" class="form-select"></select>
            </div>
            <div class="col-md-3">
              <label class="form-label">Lingua target *</label>
              <select id="m_target" class="form-select" required></select>
            </div>
            <div class="col-md-2">
              <label class="form-label">ModuloID</label>
              <input type="number" id="m_mod" class="form-control" placeholder="">
            </div>
            <div class="col-md-3">
              <label class="form-label">Cerca</label>
              <input type="search" id="m_q" class="form-control" placeholder="chiave o valore base">
            </div>
            <div class="col-md-1 text-end">
              <button class="btn btn-secondary w-100" type="submit">Cerca</button>
            </div>
          </form>
        </div>
      </div>

      <div class="card mt-3 shadow-sm">
        <div class="table-responsive">
          <table class="table table-hover align-middle mb-0" id="tblMissing">
            <thead class="table-light">
              <tr>
                <th style="width:36px"><input type="checkbox" id="m_check_all"></th>
                <th>Chiave</th>
                <th style="width:110px">Modulo</th>
                <th class="max-w-520">Valore (base)</th>
              </tr>
            </thead>
            <tbody></tbody>
          </table>
        </div>
        <div class="card-footer d-flex align-items-center flex-wrap gap-2">
          <div class="small text-muted" id="missingInfo"></div>
          <div class="ms-auto d-flex gap-2">
            <button id="btnCreateEmpty" class="btn btn-outline-primary">Crea TUTTE vuote</button>
            <button id="btnCloneFromBase" class="btn btn-primary">Clona TUTTE da base</button>
            <button id="btnCreateSelectedEmpty" class="btn btn-outline-primary">Crea SELEZIONATE vuote</button>
            <button id="btnCloneSelectedFromBase" class="btn btn-primary">Clona SELEZIONATE da base</button>
          </div>
          <nav class="ms-2"><ul class="pagination mb-0" id="pagerMissing"></ul></nav>
        </div>
      </div>
    </div>

    <!-- Diff pane -->
    <div class="tab-pane fade" id="pane-diff">
      <div class="d-flex align-items-center mb-3">
        <h2 class="h5 mb-0">Differenze tra lingue</h2>
        <div class="ms-auto d-flex gap-2">
          <button id="btnDiffCSV" class="btn btn-outline-secondary btn-sm">Esporta CSV</button>
        </div>
      </div>
      <div class="card shadow-sm">
        <div class="card-body">
          <form id="diffForm" class="row g-2 align-items-end">
            <div class="col-md-3">
              <label class="form-label">Lingua base *</label>
              <select id="d_base" class="form-select" required></select>
            </div>
            <div class="col-md-3">
              <label class="form-label">Lingua target *</label>
              <select id="d_target" class="form-select" required></select>
            </div>
            <div class="col-md-2">
              <label class="form-label">ModuloID</label>
              <input type="number" id="d_mod" class="form-control" placeholder="">
            </div>
            <div class="col-md-3">
              <label class="form-label">Cerca</label>
              <input type="search" id="d_q" class="form-control" placeholder="chiave / valore">
            </div>
            <div class="col-md-1 text-end">
              <button class="btn btn-secondary w-100" type="submit">Cerca</button>
            </div>
          </form>
        </div>
      </div>

      <div class="card mt-3 shadow-sm">
        <div class="table-responsive">
          <table class="table table-hover align-middle mb-0" id="tblDiff">
            <thead class="table-light">
              <tr>
                <th style="width:36px"><input type="checkbox" id="d_check_all"></th>
                <th>Chiave</th>
                <th style="width:110px">Modulo</th>
                <th class="max-w-520">Base</th>
                <th class="max-w-520">Target</th>
              </tr>
            </thead>
            <tbody></tbody>
          </table>
        </div>
        <div class="card-footer d-flex align-items-center flex-wrap gap-2">
          <div class="small text-muted" id="diffInfo"></div>
          <div class="ms-auto d-flex gap-2">
            <button id="btnAlignAll" class="btn btn-primary">Allinea TUTTE (base → target)</button>
            <button id="btnAlignSelected" class="btn btn-outline-primary">Allinea SELEZIONATE</button>
          </div>
          <nav class="ms-2"><ul class="pagination mb-0" id="pagerDiff"></ul></nav>
        </div>
      </div>
    </div>
  </div>
</div>

<!-- Modal edit -->
<div class="modal fade" id="editModal" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-lg modal-dialog-centered">
    <div class="modal-content">
      <form id="editForm">
        <div class="modal-header">
          <h5 class="modal-title">Etichetta</h5>
          <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
        </div>
        <div class="modal-body">
          <input type="hidden" name="ID" id="e_id">
          <div class="row g-3">
            <div class="col-md-3">
              <label class="form-label">Lingua *</label>
              <input name="lang" id="e_lang" class="form-control" required>
            </div>
            <div class="col-md-4">
              <label class="form-label">Chiave *</label>
              <input name="chiave" id="e_chiave" class="form-control" required>
              <div class="form-text">es: btnSubmit, etiHome</div>
            </div>
            <div class="col-md-3">
              <label class="form-label">ModuloID</label>
              <input type="number" name="moduloID" id="e_mod" class="form-control" value="0">
            </div>
            <div class="col-12">
              <label class="form-label">Valore</label>
              <textarea name="valore" id="e_valore" class="form-control" rows="3"></textarea>
            </div>
          </div>
        </div>
        <div class="modal-footer">
          <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Chiudi</button>
          <button type="submit" class="btn btn-primary">Salva</button>
        </div>
      </form>
    </div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
const API = 'api.php';
let state = { page: 1, per_page: 20, lang: '', q: '', moduloID: '' };
let miss = { page: 1, per_page: 50, base_lang: '', target_lang: '', q: '', moduloID: '' };
let diff = { page: 1, per_page: 50, base_lang: '', target_lang: '', q: '', moduloID: '' };

const fLang = document.getElementById('f_lang');
const fMod = document.getElementById('f_mod');
const fQ = document.getElementById('f_q');
const tblBody = document.querySelector('#tbl tbody');
const pager = document.getElementById('pager');
const countInfo = document.getElementById('countInfo');
const editModalEl = document.getElementById('editModal');
const editModal = new bootstrap.Modal(editModalEl);
const editForm = document.getElementById('editForm');
const btnNew = document.getElementById('btnNew');
const btnBuild = document.getElementById('btnBuild');

// Missing refs
const mBase = document.getElementById('m_base');
const mTarget = document.getElementById('m_target');
const mMod = document.getElementById('m_mod');
const mQ = document.getElementById('m_q');
const tblMissingBody = document.querySelector('#tblMissing tbody');
const pagerMissing = document.getElementById('pagerMissing');
const missingInfo = document.getElementById('missingInfo');
const btnCreateEmpty = document.getElementById('btnCreateEmpty');
const btnCloneFromBase = document.getElementById('btnCloneFromBase');
const btnCreateSelectedEmpty = document.getElementById('btnCreateSelectedEmpty');
const btnCloneSelectedFromBase = document.getElementById('btnCloneSelectedFromBase');
const mCheckAll = document.getElementById('m_check_all');
const btnMissingCSV = document.getElementById('btnMissingCSV');

// Diff refs
const dBase = document.getElementById('d_base');
const dTarget = document.getElementById('d_target');
const dMod = document.getElementById('d_mod');
const dQ = document.getElementById('d_q');
const tblDiffBody = document.querySelector('#tblDiff tbody');
const pagerDiff = document.getElementById('pagerDiff');
const diffInfo = document.getElementById('diffInfo');
const dCheckAll = document.getElementById('d_check_all');
const btnAlignAll = document.getElementById('btnAlignAll');
const btnAlignSelected = document.getElementById('btnAlignSelected');
const btnDiffCSV = document.getElementById('btnDiffCSV');

/* CRUD base */
document.getElementById('filterForm').addEventListener('submit', (e) => {
  e.preventDefault();
  state.page = 1;
  state.lang = fLang.value;
  state.q = fQ.value;
  state.moduloID = fMod.value;
  load();
});

btnNew.addEventListener('click', () => {
  editForm.reset();
  document.getElementById('e_id').value = '';
  editModal.show();
});

editForm.addEventListener('submit', async (e) => {
  e.preventDefault();
  const formData = new FormData(editForm);
  const id = formData.get('ID');
  formData.append('action', id ? 'update' : 'create');
  const res = await fetch(API, { method: 'POST', body: formData });
  const j = await res.json();
  if (!j.ok) return alert(j.error || 'Errore');
  editModal.hide();
  load();
});

btnBuild.addEventListener('click', async () => {
  if (!confirm('Rigenerare i file di tutte le lingue?')) return;
  const res = await fetch(API + '?action=build_files');
  const j = await res.json();
  if (!j.ok) return alert(j.error || 'Errore durante la rigenerazione');
  alert('File rigenerati: ' + j.written.length);
});

async function loadLangs() {
  const res = await fetch(API + '?action=distinct_langs');
  const j = await res.json();
  const opts = (j.langs || []).map(ln => `<option>${ln}</option>`).join('');
  fLang.innerHTML = '<option value="">(tutte)</option>' + opts;
  mBase.innerHTML = '<option value="">(nessuna)</option>' + opts;
  mTarget.innerHTML = opts;
  dBase.innerHTML = opts;
  dTarget.innerHTML = opts;
}

async function load(page = state.page) {
  state.page = page;
  const params = new URLSearchParams({
    action: 'list',
    page: state.page,
    per_page: state.per_page,
    lang: state.lang,
    q: state.q,
    moduloID: state.moduloID
  });
  const res = await fetch(API + '?' + params.toString());
  const j = await res.json();
  if (!j.ok) { alert(j.error || 'Errore'); return; }
  renderTable(j.items || []);
  renderPager(j.total, j.page, j.per_page);
  countInfo.textContent = `Totale: ${j.total}`;
}

function renderTable(items) {
  tblBody.innerHTML = '';
  for (const it of items) {
    const tr = document.createElement('tr');
    tr.innerHTML = `
      <td>${it.ID}</td>
      <td><span class="badge text-bg-secondary">${it.lang}</span></td>
      <td class="fw-semibold">${it.chiave}</td>
      <td><div class="text-truncate max-w-520">${escapeHtml(it.valore)}</div></td>
      <td>${it.moduloID}</td>
      <td class="text-end">
        <button class="btn btn-sm btn-outline-primary me-2" data-action="edit">Modifica</button>
        <button class="btn btn-sm btn-outline-danger" data-action="del">Elimina</button>
      </td>`;
    tr.querySelector('[data-action="edit"]').addEventListener('click', () => openEdit(it));
    tr.querySelector('[data-action="del"]').addEventListener('click', () => del(it));
    tblBody.appendChild(tr);
  }
}

function renderPager(total, page, per) {
  const pages = Math.max(1, Math.ceil(total / per));
  pager.innerHTML = '';
  for (let p = 1; p <= pages; p++) {
    const li = document.createElement('li');
    li.className = 'page-item ' + (p === page ? 'active' : '');
    const a = document.createElement('a');
    a.className = 'page-link'; a.textContent = p; a.href = '#';
    a.addEventListener('click', (e) => { e.preventDefault(); load(p); });
    li.appendChild(a);
    pager.appendChild(li);
  }
}

function openEdit(it) {
  document.getElementById('e_id').value = it.ID;
  document.getElementById('e_lang').value = it.lang;
  document.getElementById('e_chiave').value = it.chiave;
  document.getElementById('e_mod').value = it.moduloID;
  document.getElementById('e_valore').value = it.valore;
  editModal.show();
}

async function del(it) {
  if (!confirm('Eliminare la riga #' + it.ID + ' ?')) return;
  const fd = new FormData();
  fd.append('action', 'delete'); fd.append('ID', it.ID);
  const res = await fetch(API, { method: 'POST', body: fd });
  const j = await res.json();
  if (!j.ok) return alert(j.error || 'Errore');
  load();
}

function escapeHtml(s) {
  return (s ?? '').toString()
    .replaceAll('&','&amp;')
    .replaceAll('<','&lt;')
    .replaceAll('>','&gt;')
    .replaceAll('"','&quot;')
    .replaceAll("'",'&#039;');
}

/* Missing */
document.getElementById('missingForm').addEventListener('submit', (e) => {
  e.preventDefault();
  miss.page = 1;
  miss.base_lang = mBase.value;
  miss.target_lang = mTarget.value;
  miss.q = mQ.value;
  miss.moduloID = mMod.value;
  loadMissing();
});

async function loadMissing(page = miss.page) {
  miss.page = page;
  if (!miss.target_lang) { alert('Seleziona la lingua target'); return; }
  const params = new URLSearchParams({
    action: 'missing',
    page: miss.page,
    per_page: miss.per_page,
    target_lang: miss.target_lang,
    base_lang: miss.base_lang,
    q: miss.q,
    moduloID: miss.moduloID
  });
  const res = await fetch(API + '?' + params.toString());
  const j = await res.json();
  if (!j.ok) { alert(j.error || 'Errore'); return; }
  renderMissing(j.items || [], j.has_base);
  renderPagerMissing(j.total, j.page, j.per_page);
  missingInfo.textContent = `Mancanti: ${j.total}`;
  document.getElementById('btnCloneFromBase').disabled = !j.has_base;
  document.getElementById('btnCloneSelectedFromBase').disabled = !j.has_base;
}

function renderMissing(items, hasBase) {
  tblMissingBody.innerHTML = '';
  for (const it of items) {
    const tr = document.createElement('tr');
    tr.dataset.chiave = it.chiave;
    tr.dataset.moduloId = it.moduloID;
    tr.innerHTML = `
      <td><input class="m_row_check form-check-input" type="checkbox"></td>
      <td class="fw-semibold">${it.chiave}</td>
      <td>${it.moduloID}</td>
      <td><div class="text-truncate max-w-520">${hasBase ? escapeHtml(it.base_val ?? '') : '-'}</div></td>`;
    tblMissingBody.appendChild(tr);
  }
}

function renderPagerMissing(total, page, per) {
  const pages = Math.max(1, Math.ceil(total / per));
  pagerMissing.innerHTML = '';
  for (let p = 1; p <= pages; p++) {
    const li = document.createElement('li');
    li.className = 'page-item ' + (p === page ? 'active' : '');
    const a = document.createElement('a');
    a.className = 'page-link'; a.textContent = p; a.href = '#';
    a.addEventListener('click', (e) => { e.preventDefault(); loadMissing(p); });
    li.appendChild(a);
    pagerMissing.appendChild(li);
  }
}

mCheckAll.addEventListener('change', () => {
  document.querySelectorAll('.m_row_check').forEach(ch => ch.checked = mCheckAll.checked);
});

btnCreateEmpty.addEventListener('click', async () => {
  if (!miss.target_lang) return alert('Seleziona la lingua target');
  if (!confirm('Creare TUTTE le chiavi mancanti come vuote in ' + miss.target_lang + '?')) return;
  const fd = new FormData();
  fd.append('action','bulk_create_missing');
  fd.append('target_lang', miss.target_lang);
  if (miss.base_lang) fd.append('base_lang', miss.base_lang);
  if (miss.moduloID !== '') fd.append('moduloID', miss.moduloID);
  fd.append('copy_from_base','0');
  const res = await fetch(API, { method:'POST', body: fd });
  const j = await res.json();
  if (!j.ok) return alert(j.error || 'Errore');
  alert('Create ' + j.inserted + ' etichette.');
  loadMissing(1);
});

btnCloneFromBase.addEventListener('click', async () => {
  if (!miss.target_lang) return alert('Seleziona la lingua target');
  if (!miss.base_lang) return alert('Scegli una lingua base per clonare i valori');
  if (!confirm('Clonare TUTTE le mancanti dalla base "' + miss.base_lang + '"?')) return;
  const fd = new FormData();
  fd.append('action','bulk_create_missing');
  fd.append('target_lang', miss.target_lang);
  fd.append('base_lang', miss.base_lang);
  if (miss.moduloID !== '') fd.append('moduloID', miss.moduloID);
  fd.append('copy_from_base','1');
  const res = await fetch(API, { method:'POST', body: fd });
  const j = await res.json();
  if (!j.ok) return alert(j.error || 'Errore');
  alert('Clonate ' + j.inserted + ' etichette.');
  loadMissing(1);
});

btnCreateSelectedEmpty.addEventListener('click', async () => {
  const items = getSelectedMissing();
  if (!items.length) return alert('Nessuna riga selezionata');
  const fd = new FormData();
  fd.append('action','bulk_create_selected');
  fd.append('target_lang', miss.target_lang);
  if (miss.base_lang) fd.append('base_lang', miss.base_lang);
  fd.append('copy_from_base','0');
  fd.append('items', JSON.stringify(items));
  const res = await fetch(API, { method:'POST', body: fd });
  const j = await res.json();
  if (!j.ok) return alert(j.error || 'Errore');
  alert('Create ' + j.inserted + ' etichette.');
  loadMissing(miss.page);
});

btnCloneSelectedFromBase.addEventListener('click', async () => {
  if (!miss.base_lang) return alert('Serve una lingua base per clonare i valori');
  const items = getSelectedMissing();
  if (!items.length) return alert('Nessuna riga selezionata');
  const fd = new FormData();
  fd.append('action','bulk_create_selected');
  fd.append('target_lang', miss.target_lang);
  fd.append('base_lang', miss.base_lang);
  fd.append('copy_from_base','1');
  fd.append('items', JSON.stringify(items));
  const res = await fetch(API, { method:'POST', body: fd });
  const j = await res.json();
  if (!j.ok) return alert(j.error || 'Errore');
  alert('Clonate ' + j.inserted + ' etichette.');
  loadMissing(miss.page);
});

function getSelectedMissing() {
  const out = [];
  document.querySelectorAll('#tblMissing tbody tr').forEach(tr => {
    const chk = tr.querySelector('.m_row_check');
    if (chk && chk.checked) {
      out.push({ chiave: tr.dataset.chiave, moduloID: parseInt(tr.dataset.moduloId || '0',10) });
    }
  });
  return out;
}

btnMissingCSV.addEventListener('click', () => {
  if (!miss.target_lang) return alert('Seleziona la lingua target');
  const params = new URLSearchParams({
    action: 'missing_csv',
    target_lang: miss.target_lang,
    base_lang: miss.base_lang,
    q: miss.q,
    moduloID: miss.moduloID
  });
  window.location = API + '?' + params.toString();
});

/* Diff */
document.getElementById('diffForm').addEventListener('submit', (e) => {
  e.preventDefault();
  diff.page = 1;
  diff.base_lang = dBase.value;
  diff.target_lang = dTarget.value;
  diff.q = dQ.value;
  diff.moduloID = dMod.value;
  loadDiff();
});

async function loadDiff(page = diff.page) {
  diff.page = page;
  if (!diff.base_lang || !diff.target_lang) { alert('Seleziona base e target'); return; }
  const params = new URLSearchParams({
    action: 'diff',
    page: diff.page,
    per_page: diff.per_page,
    base_lang: diff.base_lang,
    target_lang: diff.target_lang,
    q: diff.q,
    moduloID: diff.moduloID
  });
  const res = await fetch(API + '?' + params.toString());
  const j = await res.json();
  if (!j.ok) { alert(j.error || 'Errore'); return; }
  renderDiff(j.items || []);
  renderPagerDiff(j.total, j.page, j.per_page);
  diffInfo.textContent = `Differenze: ${j.total}`;
}

function renderDiff(items) {
  tblDiffBody.innerHTML = '';
  for (const it of items) {
    const tr = document.createElement('tr');
    tr.dataset.chiave = it.chiave;
    tr.dataset.moduloId = it.moduloID;
    tr.innerHTML = `
      <td><input class="d_row_check form-check-input" type="checkbox"></td>
      <td class="fw-semibold">${it.chiave}</td>
      <td>${it.moduloID}</td>
      <td class="diff-cell"><div class="text-truncate max-w-520" title="${escapeHtml(it.base_val ?? '')}">${escapeHtml(it.base_val ?? '')}</div></td>
      <td class="diff-cell"><div class="text-truncate max-w-520" title="${escapeHtml(it.target_val ?? '')}">${escapeHtml(it.target_val ?? '')}</div></td>`;
    tblDiffBody.appendChild(tr);
  }
}

function renderPagerDiff(total, page, per) {
  const pages = Math.max(1, Math.ceil(total / per));
  pagerDiff.innerHTML = '';
  for (let p = 1; p <= pages; p++) {
    const li = document.createElement('li');
    li.className = 'page-item ' + (p === page ? 'active' : '');
    const a = document.createElement('a');
    a.className = 'page-link'; a.textContent = p; a.href = '#';
    a.addEventListener('click', (e) => { e.preventDefault(); loadDiff(p); });
    li.appendChild(a);
    pagerDiff.appendChild(li);
  }
}

dCheckAll.addEventListener('change', () => {
  document.querySelectorAll('.d_row_check').forEach(ch => ch.checked = dCheckAll.checked);
});

btnAlignSelected.addEventListener('click', async () => {
  const items = [];
  document.querySelectorAll('#tblDiff tbody tr').forEach(tr => {
    const chk = tr.querySelector('.d_row_check');
    if (chk && chk.checked) {
      items.push({ chiave: tr.dataset.chiave, moduloID: parseInt(tr.dataset.moduloId || '0',10) });
    }
  });
  if (!items.length) return alert('Nessuna riga selezionata');
  const fd = new FormData();
  fd.append('action','update_from_base_selected');
  fd.append('base_lang', diff.base_lang);
  fd.append('target_lang', diff.target_lang);
  fd.append('items', JSON.stringify(items));
  const res = await fetch(API, { method:'POST', body: fd });
  const j = await res.json();
  if (!j.ok) return alert(j.error || 'Errore');
  alert('Allineate ' + j.updated + ' etichette.');
  loadDiff(diff.page);
});

btnAlignAll.addEventListener('click', async () => {
  if (!confirm('Allineare TUTTE le differenze (base → target)?')) return;
  const fd = new FormData();
  fd.append('action','update_from_base_all');
  fd.append('base_lang', diff.base_lang);
  fd.append('target_lang', diff.target_lang);
  if (diff.moduloID !== '') fd.append('moduloID', diff.moduloID);
  fd.append('q', diff.q);
  const res = await fetch(API, { method:'POST', body: fd });
  const j = await res.json();
  if (!j.ok) return alert(j.error || 'Errore');
  alert('Allineate ' + j.updated + ' etichette.');
  loadDiff(1);
});

btnDiffCSV.addEventListener('click', () => {
  if (!diff.base_lang || !diff.target_lang) return alert('Seleziona base e target');
  const params = new URLSearchParams({
    action: 'diff_csv',
    base_lang: diff.base_lang,
    target_lang: diff.target_lang,
    q: diff.q,
    moduloID: diff.moduloID
  });
  window.location = API + '?' + params.toString();
});

// Init
loadLangs().then(() => { load(); });
</script>
</body>
</html>
