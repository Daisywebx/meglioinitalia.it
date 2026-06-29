const dropZone = document.getElementById('drop-zone');
const fileInput = document.getElementById('file-input');
const fileInfo = document.getElementById('file-info');
const fileNameDisplay = document.getElementById('file-name');

// Evidenzia la zona quando si trascina il file sopra
['dragenter', 'dragover'].forEach(eventName => {
    dropZone.addEventListener(eventName, (e) => {
        e.preventDefault();
        dropZone.classList.add('drag-over');
    }, false);
});

// Rimuovi evidenziazione quando si esce
['dragleave', 'drop'].forEach(eventName => {
    dropZone.addEventListener(eventName, (e) => {
        e.preventDefault();
        dropZone.classList.remove('drag-over');
    }, false);
});

// Gestisci il drop del file
dropZone.addEventListener('drop', (e) => {
    const dt = e.dataTransfer;
    const files = dt.files;
    fileInput.files = files; // Assegna i file trascinati all'input nascosto
    updateFileInfo(files[0]);
});

// Gestisci la selezione classica (click)
fileInput.addEventListener('change', (e) => {
    if (fileInput.files.length > 0) {
        updateFileInfo(fileInput.files[0]);
    }
});

function updateFileInfo(file) {
    if (file) {
        fileNameDisplay.textContent = file.name;
        fileInfo.classList.remove('d-none');
        // Aggiungi un feedback visivo alla drop zone
        dropZone.style.borderColor = '#198754';
    }
}