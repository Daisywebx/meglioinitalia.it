// Gestione termini ed eccezioni
let newTermineId = 0;
let newEccezioneId = 0;

// Aggiunta riga per nuovo termine
function addRowTermine() {
  var contentTermini = "";

  contentTermini =
    "<tr id='newTermine_" +
    newTermineId +
    "'>" +
    "<td><input class='termine' type='text' value=''/></td>" +
    "<td><div id='btnDelTerm_" + newTermineId +"'>" +
    "<i class='bi bi-trash text-danger' onClick=deleteItem('newTermine'," + newTermineId + ")></i>" + 
    "</div></td></tr>";

  $("#tbodyTermini").prepend(contentTermini);
  newTermineId++;
}

// Aggiunta riga per nuova eccezione
function addRowEccezione() {
  var contentEccezioni = "";

  contentEccezioni +=
    "<tr style='display: block;' id='newEccezione_" +
    newEccezioneId +
    "' ><td style='display: flex;'><div style='width: 50%; display: flex;'><input class='eccezione' type='text' value=''/></div>";

  contentEccezioni +=
    "<div style='width: 50%; display: flex;'><input class='eccezioneRes' id='' type='text' value=''/></div> <button type='button' id=btnDelEcc_" +
    newEccezioneId +
    " class='btn btnDel'><i class='bi bi-trash text-danger' onClick=deleteItem('newEccezione'," +
    newEccezioneId +
    ")></i></button></td></tr>";

  $("#tbodyEccezioni").prepend(contentEccezioni);
  newEccezioneId++;
}
